CREATE DATABASE ITSERVICEDESK_ANALYTICS;
USE ITSERVICEDESK_ANALYTICS;
Select * FROM IncidentData;
SELECT COUNT(*) AS TotalIncidents FROM IncidentData;
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'IncidentData'
ORDER BY ORDINAL_POSITION;
SELECT TOP 10
    Priority,
    Support_Level,
    Created_Date,
    Resolved_Date
FROM IncidentData;
SELECT DISTINCT Priority
FROM IncidentData;

SELECT DISTINCT Support_Level
FROM IncidentData;

SELECT
    Priority,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY Priority
ORDER BY Total_Incidents DESC;
SELECT DISTINCT Support_Level
FROM IncidentData;
SELECT DISTINCT Priority
FROM IncidentData;

ALTER TABLE IncidentData
ADD Priority_Label NVARCHAR(10),
    Support_Level_Label NVARCHAR(10);

UPDATE IncidentData
SET
    Priority_Label =
        CASE
            WHEN Priority = 1 THEN 'P1'
            WHEN Priority = 2 THEN 'P2'
            WHEN Priority = 3 THEN 'P3'
            WHEN Priority = 4 THEN 'P4'
        END,

    Support_Level_Label =
        CASE
            WHEN Support_Level = 1 THEN 'L1'
            WHEN Support_Level = 2 THEN 'L2'
            WHEN Support_Level = 3 THEN 'L3'
        END;
SELECT DISTINCT
    Priority,
    Priority_Label,
    Support_Level,
    Support_Level_Label
FROM IncidentData;

SELECT
    Priority_Label,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY Priority_Label
ORDER BY Total_Incidents DESC;

SELECT
    Support_Level_Label,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY Support_Level_Label
ORDER BY Total_Incidents DESC;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(Priority_Label) AS Valid_Priorities,
    COUNT(Support_Level_Label) AS Valid_Support_Levels
FROM IncidentData;

--IT service categories which generate the highest number of incidents
SELECT
    Category,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY Category
ORDER BY Total_Incidents DESC;

--During which month does the company receive the highest number of incidents?

SELECT 
    YEAR(Created_Date)AS Incident_Year,
    MONTH(Created_Date)AS Incident_Month,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY
    YEAR(Created_Date),
    MONTH(Created_Date)
ORDER BY 
    Incident_Year,
    Incident_Month;

SELECT
    Support_Level_Label,
    COUNT(*) AS Total_Incidents
FROM IncidentData
GROUP BY Support_Level_Label
ORDER BY Total_Incidents DESC;

-- Which priority category takes the longest time to resolve?
SELECT
    Priority_Label,
    COUNT(*) AS Total_Incidents,
    ROUND(AVG(Resolution_Hours), 2)
        AS Avg_Resolution_Hours
FROM IncidentData
GROUP BY Priority_Label
ORDER BY Avg_Resolution_Hours DESC;

--How many incidents were resolved within their agreed SLA?

SELECT
    SLA_Breached,
    COUNT(*) AS Total_Incidents,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM IncidentData), 2
    ) AS Percentage
FROM IncidentData
GROUP BY SLA_Breached;

--analyse the average resolution time across different support levels.

SELECT
    Support_Level_Label,
    COUNT(*) AS Total_Incidents,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours
FROM IncidentData
GROUP BY Support_Level_Label
ORDER BY Avg_Resolution_Hours;

--how many incidents were escalated.
SELECT
    Escalated,
    COUNT(*) AS Total_Incidents,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM IncidentData), 2
    ) AS Percentage
FROM IncidentData
GROUP BY Escalated;

--how many incidents were reopened after being marked as resolved.
SELECT
    Reopened,
    COUNT(*) AS Total_Incidents,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM IncidentData), 2
    ) AS Percentage
FROM IncidentData
GROUP BY Reopened;

--FCR Analysis
SELECT
    FCR,
    COUNT(*) AS Total_Incidents,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM IncidentData), 2
    ) AS Percentage
FROM IncidentData
GROUP BY FCR;

--which incident categories take the longest to resolve.
SELECT
    Category,
    COUNT(*) AS Total_Incidents,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours
FROM IncidentData
GROUP BY Category
ORDER BY Avg_Resolution_Hours DESC;

--We want to identify which priority level has the highest and lowest SLA compliance.
SELECT
    Priority_Label,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN SLA_Breached = 0 THEN 1
        ELSE 0
    END) AS SLA_Met,
    SUM(CASE
        WHEN SLA_Breached = 1 THEN 1
        ELSE 0
    END) AS SLA_Breached,
    ROUND(
        SUM(CASE
            WHEN SLA_Breached = 0 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS SLA_Compliance_Percentage
FROM IncidentData
GROUP BY Priority_Label
ORDER BY SLA_Compliance_Percentage DESC;

--Identify which incident categories contribute most to SLA breaches.
SELECT
    Category,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN SLA_Breached = 1 THEN 1
        ELSE 0
    END) AS SLA_Breached_Count,
    ROUND(
        SUM(CASE
            WHEN SLA_Breached = 1 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS SLA_Breach_Percentage
FROM IncidentData
GROUP BY Category
ORDER BY SLA_Breach_Percentage DESC;

--Identify which support level has the highest escalation rate.
SELECT
    Support_Level_Label,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN Escalated = 1 THEN 1
        ELSE 0
    END) AS Escalated_Incidents,
    ROUND(
        SUM(CASE
            WHEN Escalated = 1 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS Escalation_Percentage
FROM IncidentData
GROUP BY Support_Level_Label
ORDER BY Escalation_Percentage DESC;

--Identify which incident categories have the highest percentage of reopened incidents.
SELECT
    Category,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN Reopened = 1 THEN 1
        ELSE 0
    END) AS Reopened_Incidents,
    ROUND(
        SUM(CASE
            WHEN Reopened = 1 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS Reopen_Percentage
FROM IncidentData
GROUP BY Category
ORDER BY Reopen_Percentage DESC;

--Identify which incident categories have the highest and lowest First Contact Resolution rates.
SELECT
    Category,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN FCR = 1 THEN 1
        ELSE 0
    END) AS FCR_Incidents,
    ROUND(
        SUM(CASE
            WHEN FCR = 1 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS FCR_Percentage
FROM IncidentData
GROUP BY Category
ORDER BY FCR_Percentage DESC;

--Identify how many incidents each agent handles and their average resolution time.
SELECT
    Agent,
    COUNT(*) AS Total_Incidents,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours,
    SUM(CASE
        WHEN FCR = 1 THEN 1
        ELSE 0
    END) AS FCR_Incidents,
    ROUND(
        SUM(CASE
            WHEN FCR = 1 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS FCR_Percentage
FROM IncidentData
GROUP BY Agent
ORDER BY Total_Incidents DESC;

--Analyse how SLA compliance changes month by month.
SELECT
    MONTH(Created_Date) AS Incident_Month,
    COUNT(*) AS Total_Incidents,
    SUM(CASE
        WHEN SLA_Breached = 0 THEN 1
        ELSE 0
    END) AS SLA_Met,
    ROUND(
        SUM(CASE
            WHEN SLA_Breached = 0 THEN 1.0
            ELSE 0
        END) * 100 / COUNT(*), 2
    ) AS SLA_Compliance_Percentage
FROM IncidentData
GROUP BY MONTH(Created_Date)
ORDER BY Incident_Month;

--Identify the five agents who resolved the highest number of incidents.
SELECT TOP 5
    Agent,
    COUNT(*) AS Total_Resolved_Incidents,
    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours,
    SUM(CASE
        WHEN SLA_Breached = 0 THEN 1
        ELSE 0
    END) AS SLA_Met_Incidents
FROM IncidentData
WHERE Resolved_Date IS NOT NULL
GROUP BY Agent
ORDER BY Total_Resolved_Incidents DESC;

--Overall Service Desk Performance Summary
SELECT
    COUNT(*) AS Total_Incidents,

    SUM(CASE
        WHEN SLA_Breached = 0 THEN 1
        ELSE 0
    END) AS SLA_Met,

    ROUND(
        SUM(CASE WHEN SLA_Breached = 0 THEN 1.0 ELSE 0 END)
        * 100 / COUNT(*), 2
    ) AS SLA_Compliance_Percentage,

    SUM(CASE
        WHEN Escalated = 1 THEN 1
        ELSE 0
    END) AS Escalated_Incidents,

    SUM(CASE
        WHEN Reopened = 1 THEN 1
        ELSE 0
    END) AS Reopened_Incidents,

    ROUND(
        SUM(CASE WHEN Reopened = 1 THEN 1.0 ELSE 0 END)
        * 100 / COUNT(*), 2
    ) AS Reopen_Percentage,

    SUM(CASE
        WHEN FCR = 1 THEN 1
        ELSE 0
    END) AS FCR_Incidents,

    ROUND(
        SUM(CASE WHEN FCR = 1 THEN 1.0 ELSE 0 END)
        * 100 / COUNT(*), 2
    ) AS FCR_Percentage,

    ROUND(AVG(Resolution_Hours), 2) AS Avg_Resolution_Hours

FROM IncidentData;
SELECT
    FCR,
    COUNT(*) AS Incident_Count
FROM IncidentData
GROUP BY FCR
ORDER BY FCR;

USE ITSERVICEDESK_ANALYTICS;
SELECT
    FCR,
    COUNT(*) AS Incident_Count
FROM IncidentData
GROUP BY FCR
ORDER BY FCR;