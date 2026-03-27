--
-- Guillaume NIVET le 02/09/2024
--
--
--
-- getGeoCode :
-----------------------------------
 CREATE OR REPLACE PROCEDURE gnivet1.getGeoCode(
    IN  City      CHAR(50),
    IN  APIKEY    VARCHAR(200),
    OUT Latitude  FLOAT,
    OUT Longitude FLOAT,
    OUT Place     VARCHAR(100)
)
LANGUAGE SQL
RESULT SETS 0
BEGIN
    DECLARE url VARCHAR(500);
    SET url = 'https://api.openweathermap.org/data/2.5/weather?q='
              CONCAT SYSTOOLS.URLENCODE(TRIM(City), '')
              CONCAT '&appid='
              CONCAT SYSTOOLS.URLENCODE(TRIM(APIKEY),'');

    SELECT Lat, Lon, PName
    INTO Latitude, Longitude, Place
    FROM JSON_TABLE(
        SYSTOOLS.HTTPGETCLOB(url, NULL),
        '$'
        COLUMNS
        (
            Lat    FLOAT     PATH '$.coord.lat',
            Lon    FLOAT     PATH '$.coord.lon',
            PName  VARCHAR(100) PATH '$.name'
        )
        ERROR ON ERROR
    ) AS x;
END;

