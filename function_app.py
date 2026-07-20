import azure.functions as func
import datetime
import json
import logging
import os
import pymssql

app = func.FunctionApp()


@app.function_name(name="lookup_pickup")
@app.route(route="lookup_pickup", methods=["GET"], auth_level=func.AuthLevel.FUNCTION)
def lookup_pickup(req: func.HttpRequest) -> func.HttpResponse:
    pkup_nbr_raw = req.params.get("pkup_nbr")
    if not pkup_nbr_raw:
        return func.HttpResponse(
            json.dumps({"error": "missing_parameter", "message": "pkup_nbr is required"}),
            status_code=400,
            mimetype="application/json",
        )

    try:
        pkup_nbr = int(pkup_nbr_raw)
    except ValueError:
        return func.HttpResponse(
            json.dumps({"error": "invalid_parameter", "message": "pkup_nbr must be an integer"}),
            status_code=400,
            mimetype="application/json",
        )

    try:
        conn = pymssql.connect(
            server=os.environ["DB_SERVER"],
            user=os.environ["DB_USER"],
            password=os.environ["DB_PASSWORD"],
            database=os.environ["DB_NAME"],
        )
        cursor = conn.cursor(as_dict=True)
        cursor.execute(
            """
            SELECT p.pkup_nbr, p.pkup_status, p.pkup_ready_dte, p.pkup_ready_tim,
                   p.pkup_close_tim, p.pkup_made_dte, p.pkup_made_tim,
                   p.ship_name, p.ship_city, p.ship_state,
                   s.PUSeqStatus, s.signature
            FROM dbo.pkup p
            LEFT JOIN dbo.pkupship s ON s.pkup_nbr = p.pkup_nbr
            WHERE p.pkup_nbr = %s
            """,
            (pkup_nbr,),
        )
        rows = cursor.fetchall()
        conn.close()
    except Exception as e:
        logging.error("Database error: %s", e)
        return func.HttpResponse(
            json.dumps({"error": "internal_error", "message": "A database error occurred"}),
            status_code=500,
            mimetype="application/json",
        )

    if not rows:
        return func.HttpResponse(
            json.dumps({"error": "not_found", "pkup_nbr": pkup_nbr}),
            status_code=404,
            mimetype="application/json",
        )

    row = rows[0]
    for key, value in row.items():
        if isinstance(value, (datetime.date, datetime.datetime, datetime.time)):
            row[key] = value.isoformat()
    row["pkupship_count"] = len(rows)

    return func.HttpResponse(
        json.dumps(row),
        status_code=200,
        mimetype="application/json",
    )
