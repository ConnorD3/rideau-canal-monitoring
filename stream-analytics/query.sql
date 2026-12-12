WITH RideauData AS (
SELECT
    CONCAT(location, '-', CAST(System.Timestamp() AS nvarchar(max))) AS documentId,
    location,
    ROUND(AVG(iceThicknessCm), 2) AS AvgIceThickness,
    MIN(iceThicknessCm) AS MinIceThickness,
    MAX(iceThicknessCm) AS MaxIceThickness,
    ROUND(AVG(surfaceTempC), 2) AS AvgSurfaceTemp,
    MIN(surfaceTempC) AS MinSurfaceTemp,
    MAX(surfaceTempC) AS MaxSurfaceTemp,
    MAX(snowThicknessCm) AS MaxSnowThickness,
    ROUND(AVG(externalTempC), 2) AS AvgAirTemp,
    COUNT(*) AS ReadingCount,
    CASE 
        WHEN MIN(iceThicknessCm) > 29.99 AND MAX(surfaceTempC) < -1.99 THEN 1 
        ELSE 0 
    END AS Safe,
    CASE 
        WHEN MIN(iceThicknessCm) BETWEEN 25.00 AND 29.99 AND MAX(surfaceTempC) < 0.01 THEN 1 
        ELSE 0 
    END AS Caution,
    CASE 
        WHEN MIN(iceThicknessCm) < 25.00 OR MAX(surfaceTempC) > 0.00 THEN 1 
        ELSE 0 
    END AS Unsafe
FROM
    [IoT-input]
GROUP BY 
    location, 
    TumblingWindow(minute, 5)
)
SELECT *
INTO [CosmosOutput]
FROM RideauData;

SELECT *
INTO [historical-data-output]
FROM RideauData;
