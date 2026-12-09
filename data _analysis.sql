use indigo_analysis;


##Q1. What is the total number of flights?
SELECT COUNT(*) AS Total_Flights
FROM flight_data;

##Q2. How many flights are on time, delayed and cancelled?
SELECT
    OnTimeStatus,
    COUNT(*) AS Total_Flights
FROM flight_data
GROUP BY OnTimeStatus;

##Q3. What is the average flight delay?
SELECT
    ROUND(AVG(DelayMinutes), 2) AS Average_Delay
FROM flight_data;

##Q4. Which departure airport has the highest number of flights?
SELECT
    DepartureAirport,
    COUNT(*) AS Total_Departures
FROM flight_data
GROUP BY DepartureAirport
ORDER BY Total_Departures DESC;

##Q5. Which arrival airport receives the highest number of flights?
SELECT
    ArrivalAirport,
    COUNT(*) AS Total_Arrivals
FROM flight_data
GROUP BY ArrivalAirport
ORDER BY Total_Arrivals DESC;


##Q6. Which are the top 10 busiest flight routes?
##Find the most frequently operated routes.
SELECT
    DepartureAirport,
    ArrivalAirport,
    COUNT(*) AS Total_Flights
FROM flight_data
GROUP BY DepartureAirport, ArrivalAirport
ORDER BY Total_Flights DESC
LIMIT 10;

##Q7. Which aircraft type carries the highest number of passengers?
SELECT
    AircraftType,
    SUM(TotalPassengers) AS Total_Passengers
FROM flight_data
GROUP BY AircraftType
ORDER BY Total_Passengers DESC;

##Q8. Wha0t is the cancellation percentage for each departure airport?
SELECT
    DepartureAirport,
    COUNT(*) AS Total_Flights,
    SUM(CancellationStatus) AS Cancelled_Flights,
    ROUND(
        SUM(CancellationStatus) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Percentage
FROM flight_data
GROUP BY DepartureAirport
ORDER BY Cancellation_Percentage DESC;

##Q9. What are the most common reasons for flight delays?
##Exclude records without a usable delay reason.
SELECT
    DelayReason,
    COUNT(*) AS Total_Delays
FROM flight_data
WHERE DelayMinutes > 0
AND DelayReason IS NOT NULL
AND LOWER(TRIM(DelayReason)) NOT IN ('none', 'nan', '')
GROUP BY DelayReason
ORDER BY Total_Delays DESC;

##Q10. Which aircraft type experiences the highest average delay?
SELECT
    AircraftType,
    COUNT(*) AS Total_Flights,
    ROUND(AVG(DelayMinutes), 2) AS Average_Delay
FROM flight_data
GROUP BY AircraftType
ORDER BY Average_Delay DESC;


##Q11. Which 10 routes have the highest average flight delays?
Only consider routes with at least 50 flights.
SELECT
    DepartureAirport,
    ArrivalAirport,
    COUNT(*) AS Total_Flights,
    ROUND(AVG(DelayMinutes), 2) AS Average_Delay
FROM flight_data
GROUP BY DepartureAirport, ArrivalAirport
HAVING COUNT(*) >= 50
ORDER BY Average_Delay DESC
LIMIT 10;

##Q12. Which pilots have the lowest average delay?
Consider only pilots who operated at least 20 flights.
SELECT
    PilotID,
    COUNT(*) AS Total_Flights,
    ROUND(AVG(DelayMinutes), 2) AS Average_Delay
FROM flight_data
WHERE CancellationStatus = 0
GROUP BY PilotID
HAVING COUNT(*) >= 20
ORDER BY Average_Delay ASC
LIMIT 10;

##Q13. Which airports have an average delay higher than the overall average?
SELECT
    DepartureAirport,
    ROUND(AVG(DelayMinutes), 2) AS Airport_Average_Delay
FROM flight_data
GROUP BY DepartureAirport
HAVING AVG(DelayMinutes) >
(
    SELECT AVG(DelayMinutes)
    FROM flight_data
);

##Q14. What percentage of flights falls into each delay category?
Categories:
- On Time: 0 minutes
- Minor: 1–30 minutes
- Moderate: 31–60 minutes
- Severe: More than 60 minutes
SELECT
    CASE
        WHEN DelayMinutes = 0 THEN 'On Time'
        WHEN DelayMinutes BETWEEN 1 AND 30 THEN 'Minor Delay'
        WHEN DelayMinutes BETWEEN 31 AND 60 THEN 'Moderate Delay'
        WHEN DelayMinutes > 60 THEN 'Severe Delay'
    END AS Delay_Category,

    COUNT(*) AS Total_Flights,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM flight_data), 2
    ) AS Percentage

FROM flight_data
GROUP BY Delay_Category
ORDER BY Total_Flights DESC;

##Q15. Which aircraft type has a cancellation rate higher than the overall cancellation rate?
SELECT
    AircraftType,
    COUNT(*) AS Total_Flights,
    SUM(CancellationStatus) AS Cancelled_Flights,

    ROUND(
        SUM(CancellationStatus) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Rate

FROM flight_data
GROUP BY AircraftType

HAVING
    SUM(CancellationStatus) * 100.0 / COUNT(*) >
    (
        SELECT SUM(CancellationStatus) * 100.0 / COUNT(*)
        FROM flight_data
    );


##Q16. Which is the worst-performing route for each departure airport?
Use ROW_NUMBER() to rank routes by average delay.
WITH RoutePerformance AS
(
    SELECT
        DepartureAirport,
        ArrivalAirport,
        COUNT(*) AS Total_Flights,
        AVG(DelayMinutes) AS Average_Delay,

        ROW_NUMBER() OVER (
            PARTITION BY DepartureAirport
            ORDER BY AVG(DelayMinutes) DESC
        ) AS Route_Rank

    FROM flight_data
    GROUP BY DepartureAirport, ArrivalAirport
)

SELECT *
FROM RoutePerformance
WHERE Route_Rank = 1;

Q17. Calculate month-over-month changes in average flight delays.
WITH MonthlyDelay AS
(
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(FlightDate, '%d-%m-%Y'),
            '%Y-%m'
        ) AS Flight_Month,

        AVG(DelayMinutes) AS Average_Delay

    FROM flight_data
    GROUP BY Flight_Month
),

PreviousMonth AS
(
    SELECT
        Flight_Month,
        Average_Delay,

        LAG(Average_Delay) OVER (
            ORDER BY Flight_Month
        ) AS Previous_Month_Delay

    FROM MonthlyDelay
)

SELECT
    Flight_Month,
    ROUND(Average_Delay, 2) AS Current_Average_Delay,
    ROUND(Previous_Month_Delay, 2) AS Previous_Average_Delay,

    ROUND(
        (Average_Delay - Previous_Month_Delay)
        / NULLIF(Previous_Month_Delay, 0) * 100,
        2
    ) AS Percentage_Change

FROM PreviousMonth;

##Q18. Find the most common delay reason for each departure airport.
WITH AirportDelayReasons AS
(
    SELECT
        DepartureAirport,
        DelayReason,
        COUNT(*) AS Total_Delays,

        DENSE_RANK() OVER (
            PARTITION BY DepartureAirport
            ORDER BY COUNT(*) DESC
        ) AS Reason_Rank

    FROM flight_data

    WHERE DelayMinutes > 0
    AND DelayReason IS NOT NULL
    AND LOWER(TRIM(DelayReason)) NOT IN ('none', 'nan', '')

    GROUP BY DepartureAirport, DelayReason
)

SELECT
    DepartureAirport,
    DelayReason,
    Total_Delays
FROM AirportDelayReasons
WHERE Reason_Rank = 1;

##Q19. Find pilots whose average delay is better than the average delay of all pilots.
WITH PilotPerformance AS
(
    SELECT
        PilotID,
        AVG(DelayMinutes) AS Average_Delay,
        COUNT(*) AS Total_Flights
    FROM flight_data
    WHERE CancellationStatus = 0
    GROUP BY PilotID
)

SELECT
    PilotID,
    Total_Flights,
    ROUND(Average_Delay, 2) AS Average_Delay
FROM PilotPerformance
WHERE Average_Delay <
(
    SELECT AVG(Average_Delay)
    FROM PilotPerformance
)
ORDER BY Average_Delay;

Q20. Create a complete flight performance report.
This query combines multiple business KPIs into one report.
SELECT

    COUNT(*) AS Total_Flights,

    SUM(CancellationStatus) AS Cancelled_Flights,

    SUM(CASE
        WHEN OnTimeStatus = 'Delayed' THEN 1
        ELSE 0
    END) AS Delayed_Flights,

    SUM(CASE
        WHEN OnTimeStatus = 'OnTime' THEN 1
        ELSE 0
    END) AS OnTime_Flights,

    ROUND(AVG(DelayMinutes), 2) AS Average_Delay,

    MAX(DelayMinutes) AS Maximum_Delay,

    SUM(TotalPassengers) AS Total_Passengers,

    ROUND(
        SUM(CancellationStatus) * 100.0 / COUNT(*), 2
    ) AS Cancellation_Rate,

    ROUND(
        SUM(CASE WHEN OnTimeStatus = 'OnTime'
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS OnTime_Percentage

FROM flight_data;