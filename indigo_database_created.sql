CREATE DATABASE indigo_analysis;

USE indigo_analysis;

CREATE TABLE flight_data (
    FlightID VARCHAR(15),
    FlightDate VARCHAR(10),
    RouteType VARCHAR(20),
    AircraftUtilizationHours DECIMAL(5,2),
    DelayMinutes INT,
    CancellationStatus TINYINT,
    DelayReason VARCHAR(50),
    TotalPassengers INT,
    DepartureAirport VARCHAR(3),
    ArrivalAirport VARCHAR(3),
    PilotID VARCHAR(10),
    AircraftType VARCHAR(10),
    OnTimeStatus VARCHAR(20)
);


SELECT COUNT(*) AS Total_Records
FROM flight_data;


SELECT *
FROM flight_data
LIMIT 10;


select * from flight_data;


select count(flightId) FROM Flight_data;


USE indigo_analysis;

SELECT FlightID, FlightDate, DepartureAirport, ArrivalAirport
FROM flight_data
LIMIT 10;


INSERT INTO flight_data (
    FlightID,
    FlightDate,
    RouteType,
    AircraftUtilizationHours,
    DelayMinutes,
    CancellationStatus,
    DelayReason,
    TotalPassengers,
    DepartureAirport,
    ArrivalAirport,
    PilotID,
    AircraftType,
    OnTimeStatus
)
VALUES (
    '6E40001',
    '11-12-2026',
    'Domestic',
    5.50,
    30,
    0,
    'Weather',
    180,
    'DEL',
    'BOM',
    'P190',
    'A320',
    'Delayed'
);

INSERT INTO flight_data (
    FlightID, FlightDate, RouteType,
    AircraftUtilizationHours, DelayMinutes,
    CancellationStatus, DelayReason,
    TotalPassengers, DepartureAirport,
    ArrivalAirport, PilotID, AircraftType,
    OnTimeStatus
)
VALUES
('6E40002','12-12-2026','Domestic',4.5,0,0,'None',150,'PUN','DEL','P191','A320','OnTime'),

('6E40003','12-12-2026','Domestic',6.2,45,0,'Weather',190,'BOM','BLR','P192','B787','Delayed'),

('6E40004','12-12-2026','International',7.5,15,0,'Technical',210,'DEL','DXB','P193','A320','Delayed');


SELECT *
FROM flight_data
WHERE FlightID LIKE '6E400%';


SELECT DepartureAirport, COUNT(*) AS TotalFlights
FROM flight_data
GROUP BY DepartureAirport
ORDER BY TotalFlights DESC;



