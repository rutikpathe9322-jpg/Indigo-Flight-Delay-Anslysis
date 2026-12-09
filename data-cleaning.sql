use indigo_analysis;
SELECT
    COUNT(*) AS Total_Rows,
    SUM(DelayReason IS NULL) AS Missing_DelayReason,
    SUM(FlightID IS NULL) AS Missing_FlightID,
    SUM(DepartureAirport IS NULL) AS Missing_Departure,
    SUM(ArrivalAirport IS NULL) AS Missing_Arrival
FROM flight_data;


SELECT
    FlightID,
    COUNT(*) AS Duplicate_Count
FROM flight_data
GROUP BY FlightID
HAVING COUNT(*) > 1;SELECT
    FlightID,
    COUNT(*) AS Duplicate_Count
FROM flight_data
GROUP BY FlightID
HAVING COUNT(*) > 1;


SELECT
    OnTimeStatus,
    CancellationStatus,
    COUNT(*) AS Total_Flights
FROM flight_data
GROUP BY OnTimeStatus, CancellationStatus;



SELECT *
FROM flight_data
WHERE
    DelayMinutes < 0
    OR TotalPassengers < 0
    OR AircraftUtilizationHours < 0;
    
    
    
    ALTER TABLE flight_data
ADD COLUMN Flight_Date DATE;

UPDATE flight_data
SET Flight_Date = STR_TO_DATE(FlightDate, '%d-%m-%Y');
SELECT FlightDate, Flight_Date
FROM flight_data
LIMIT 10;


SELECT
    OnTimeStatus,
    COUNT(*) AS Total_Flights,
    SUM(DelayReason IS NULL) AS Missing_Reasons
FROM flight_data
GROUP BY OnTimeStatus;