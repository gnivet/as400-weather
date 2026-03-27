--
-- Guillaume NIVET le 02/09/2024
--
--
--
-- getForecas :
-----------------------------------
CREATE OR REPLACE PROCEDURE GNIVET1.getForecas(
    IN  Latitude FLOAT,
    IN  Longitude FLOAT,
    IN  APIKEY    VARCHAR(200),
    OUT W_Description VARCHAR(500),
    OUT CurrentTemp FLOAT,
    OUT CurrentHum FLOAT,
    OUT Wind FLOAT

)
LANGUAGE SQL
RESULT SETS 0
BEGIN

    DECLARE url VARCHAR(1000);

    -- Construire l'URL correcte
    SET url = 'https://api.openweathermap.org/data/2.5/weather?lat='
              CONCAT SYSTOOLS.URLENCODE(CAST(Latitude AS DEC(10)),'')
              CONCAT '&lon='
              CONCAT SYSTOOLS.URLENCODE(CAST(Longitude AS DEC(10)),'')
              CONCAT '&appid='
              CONCAT SYSTOOLS.URLENCODE(TRIM(APIKEY), '');

    -- Extraire les données JSON de la réponse de l'API
    SELECT W_Desc, Temp,  CurrentHum, Wind
    INTO W_Description, CurrentTemp, CurrentHum, Wind
    FROM JSON_TABLE(
        SYSTOOLS.HTTPGETCLOB(url, NULL),
        '$'
        COLUMNS
        (
            W_Desc  VARCHAR(500) PATH '$.weather[0].description',
            Temp    FLOAT        PATH '$.main.temp',
            CurrentHum FLOAT     PATH '$.main.humidity',
            Wind    FLOAT        PATH '$.wind.speed'

        )
        ERROR ON ERROR
    ) AS x;

END;


