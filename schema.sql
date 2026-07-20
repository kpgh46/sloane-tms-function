-- Tables used by the lookup_pickup function.
-- Run against a local SQL Server to stand up a dev environment.
-- Seed data uses GETDATE()/DATEADD() so scenarios stay valid over time.

CREATE TABLE dbo.pkup (
    pkup_nbr        INT           NOT NULL PRIMARY KEY,
    pkup_status     VARCHAR(20)   NULL,
    pkup_ready_dte  DATE          NULL,
    pkup_ready_tim  TIME          NULL,
    pkup_close_tim  TIME          NULL,
    pkup_made_dte   DATE          NULL,
    pkup_made_tim   TIME          NULL,
    ship_name       VARCHAR(100)  NULL,
    ship_city       VARCHAR(50)   NULL,
    ship_state      VARCHAR(2)    NULL
);

CREATE TABLE dbo.pkupship (
    pkup_nbr        INT           NOT NULL,
    PUSeqStatus     INT           NULL,
    signature       VARCHAR(200)  NULL,
    CONSTRAINT FK_pkupship_pkup FOREIGN KEY (pkup_nbr) REFERENCES dbo.pkup (pkup_nbr)
);

-- Seed data: four pickups matching the mock scenarios in mae-voice-agent tms.py.

-- 1001: scheduled today (SCHEDULED branch)
INSERT INTO dbo.pkup (pkup_nbr, pkup_status, pkup_ready_dte, pkup_ready_tim, pkup_close_tim, ship_name, ship_city, ship_state)
VALUES (1001, 'CURRENT', CAST(GETDATE() AS DATE), '09:00', '15:30', 'KEYSTONE MANUFACTURING', 'PITTSBURGH', 'PA');

-- 1002: scheduled tomorrow (ROLLED branch)
INSERT INTO dbo.pkup (pkup_nbr, pkup_status, pkup_ready_dte, pkup_ready_tim, pkup_close_tim, ship_name, ship_city, ship_state)
VALUES (1002, 'CURRENT', CAST(DATEADD(DAY, 1, GETDATE()) AS DATE), '13:00', '16:00', 'STEEL VALLEY GOODS', 'YOUNGSTOWN', 'OH');

-- 1003: completed 2 days ago, no freight, signed (NO_FREIGHT branch)
INSERT INTO dbo.pkup (pkup_nbr, pkup_status, pkup_ready_dte, pkup_ready_tim, pkup_close_tim, pkup_made_dte, pkup_made_tim, ship_name, ship_city, ship_state)
VALUES (1003, 'COMPLETE', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), '08:00', '12:00', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), '10:30', 'LAKEFRONT DISTRIBUTORS', 'CLEVELAND', 'OH');

INSERT INTO dbo.pkupship (pkup_nbr, PUSeqStatus, signature)
VALUES (1003, 89, 'J. ROBERTS');

-- 1004: completed 2 days ago, no freight, unsigned (NO_FREIGHT branch)
INSERT INTO dbo.pkup (pkup_nbr, pkup_status, pkup_ready_dte, pkup_ready_tim, pkup_close_tim, pkup_made_dte, pkup_made_tim, ship_name, ship_city, ship_state)
VALUES (1004, 'COMPLETE', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), '08:00', '12:00', CAST(DATEADD(DAY, -2, GETDATE()) AS DATE), '14:15', 'PENN BASIN SUPPLY', 'ERIE', 'PA');

INSERT INTO dbo.pkupship (pkup_nbr, PUSeqStatus, signature)
VALUES (1004, 89, NULL);

-- Second pkupship row for 1004 to exercise the multi-row (ambiguous) case
INSERT INTO dbo.pkupship (pkup_nbr, PUSeqStatus, signature)
VALUES (1004, 91, 'M. TORRES');

-- Sanity check: the same join the function runs
SELECT p.pkup_nbr, p.pkup_status, p.pkup_ready_dte, p.pkup_ready_tim,
       p.pkup_close_tim, p.pkup_made_dte, p.pkup_made_tim,
       p.ship_name, p.ship_city, p.ship_state,
       s.PUSeqStatus, s.signature
FROM dbo.pkup p
LEFT JOIN dbo.pkupship s ON s.pkup_nbr = p.pkup_nbr
ORDER BY p.pkup_nbr;
