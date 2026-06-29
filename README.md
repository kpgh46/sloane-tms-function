# Sloane TMS Azure Function

An Azure Functions app (Python v2) that serves as a read-only security gateway between the Sloane voice agent and the internal TMS SQL Server database. The internet-facing voice agent (see the [mae-voice-agent] repo and its handoff guide for the full architecture) never has direct SQL access — it calls this function instead.

## Endpoints

### `GET /api/lookup_pickup`

Retrieves pickup details by pickup number, joining data from `dbo.pkup` and `dbo.pkupship`.

**Auth:** Function-level key required.

**Query Parameters:**

| Parameter  | Type    | Required | Description       |
| ---------- | ------- | -------- | ----------------- |
| `pkup_nbr` | integer | Yes      | The pickup number |

**Response:**

| Status | Description                      |
| ------ | -------------------------------- |
| 200    | Pickup record returned as JSON   |
| 400    | Missing or invalid `pkup_nbr`    |
| 404    | No pickup found for given number |
| 500    | Database error                   |

**Example:**

```
GET /api/lookup_pickup?pkup_nbr=12345
```

## Prerequisites

- Python 3.11
- [Azure Functions Core Tools](https://learn.microsoft.com/en-us/azure/azure-functions/functions-run-local) v4
- Access to a SQL Server instance with the TMS database

## Setup

1. Create and activate a virtual environment:

    ```bash
    python -m venv .venv
    source .venv/bin/activate
    ```

2. Install dependencies:

    ```bash
    pip install -r requirements.txt
    ```

3. See `schema.sql` for the table structure and to seed a local SQL Server for testing.

4. Configure environment variables in `local.settings.json`:

    ```json
    {
    	"IsEncrypted": false,
    	"Values": {
    		"FUNCTIONS_WORKER_RUNTIME": "python",
    		"AzureWebJobsStorage": "UseDevelopmentStorage=true",
    		"DB_SERVER": "<your-sql-server>",
    		"DB_NAME": "<your-database>",
    		"DB_USER": "<your-username>",
    		"DB_PASSWORD": "<your-password>"
    	}
    }
    ```

## Running Locally

```bash
func start
```

The function will be available at `http://localhost:7071/api/lookup_pickup`.

## Deployment

Deploy to Azure using the Azure Functions Core Tools or the VS Code Azure Functions extension:

```bash
func azure functionapp publish <your-function-app-name>
```

Ensure the `DB_SERVER`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` application settings are configured in the Azure Function App.

- **Networking:** In production, the Function App must have network access to the internal TMS SQL Server (VNet integration or private endpoint). This is the main infrastructure dependency.
