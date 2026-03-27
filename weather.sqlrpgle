**free
Ctl-Opt DFTACTGRP(*NO) Option(*Srcstmt : *NodebugIO);

Dcl-F WEATHERDS WORKSTN;

// Dcl-DS *N  PSDS;
  // #Prog          Char(10)   Pos(1);
  // #JobName       Char(10)   Pos(244);
  // #User          Char(10)   Pos(254);
  // #JobNo         Zoned(6:0) Pos(264);
// End-DS;

dcl-pr getenv pointer extproc('getenv');
  *n pointer value options(*string:*trim);
end-pr;

dcl-pr setEnv         extpgm('SETENV');
end-pr;

Dcl-S ExitProcessScreen   Char(1) inz;
Dcl-S ValidScreen         Char(1);

Dcl-S weatherDesc         Char(100) Inz;
Dcl-S temperature         Zoned(5:2) Inz;
Dcl-S Latitude            Zoned(6:3) Inz;
Dcl-S Longitude           Zoned(6:3) Inz;
Dcl-S city                Char(20) Inz;
Dcl-S MAPBOX_KEY          Varchar(200) Inz;
Dcl-S WSTACK_KEY          Varchar(200) Inz;
Dcl-S Place               char(100) Inz;
Dcl-S wind                Zoned(5:2) Inz;
Dcl-S CurLat              Zoned(6:3) Inz;
Dcl-S CurLong             Zoned(6:3) Inz;
Dcl-S CurHum              Zoned(2:0) inz;
Dcl-S units               Char(6) Inz;
Dcl-S lang                Char(3) Inz;
Dcl-S description         Char(100) Inz;

ExitProcessScreen = 'N';
Init();
ProcessScreen();
*InLR = *On;
Return;

dcl-proc ProcessScreen;
  ResetErrorInd();

  Dow ExitProcessScreen = 'N';
    DisplayScreen();
    AcceptScreen();
    ValidateScreen();

    If ExitProcessScreen = 'Y';
      return;
    Endif;

    If ValidScreen = 'Y';
      ResetErrorInd();
      GetWeather();
    Endif;

  Enddo;
end-proc;

dcl-proc ValidateScreen;
  ValidScreen = 'Y';
  WTEXT = *Blanks;
  CURTEMP = *Zeros;
  WTEXT = *Blanks;
  CURWIND = *Zeros;
  CurLong = *Zeros;
  CurLat  = *Zeros;
  CurHum  = *Zeros;
  WPLACE = *Blanks;
  units = 'metric';
  lang = 'fr';

  ResetErrorInd();

  If *In03 = *On;
    ExitProcessScreen = 'Y';
    return;
  Endif;

  If WCITY = *Blanks;
    ValidScreen = 'N';
    ERRMSG = 'City must be entered';
    return;
  Endif;
end-proc;

dcl-proc GetWeather;
  city = WCITY;
  Latitude = *Zeros;
  Longitude = *Zeros;
  Place = *Blanks;

  Exec Sql
    call getGeoCode(:city, :MAPBOX_KEY, :Latitude, :Longitude, :Place);

  If SQLCODE <> *Zeros;
    ERRMSG = 'City entered may be wrong, cannot fetch weather information';
    return;
  Endif;

  //
  weatherDesc = *Blanks;
  temperature = *Zeros;
  wind = *Zeros;


  Exec Sql
  call getForecas(:Latitude, :Longitude, :MAPBOX_KEY,
  :weatherDesc, :temperature, :wind, :CurHum);


  If SQLCODE = *Zeros;
    WTEXT = weatherDesc;
    CURTEMP = temperature - 273,15;
    WPLACE = Place;
    CURWIND = wind / 1000;

    CurLong = Latitude;
    CurLat = Longitude;
    CurHum = CurHum;
  Else;
    ERRMSG = 'Unable to fetch weather information at the moment';
    return;
  Endif;
end-proc;

dcl-proc DisplayScreen;
  If ERRMSG <> *Blanks;
    *In50 = *On;
  Endif;

  Write WEATHER01;
end-proc;

dcl-proc AcceptScreen;
  Read WEATHER01;
end-proc;

dcl-proc ResetErrorInd;
  ERRMSG = *Blanks;
  *In50 = *Off;
end-proc;

dcl-proc Init;
  // Set environment variables with API Keys, setEnv is a CL program
  // which uses ADDENVVAR to set the keys. (This is to mask the keys from
  // this source code which will be in GitHub).

  setEnv();

  // Get API key stored setENV
  MAPBOX_KEY = %str(getenv('MAPBOX_KEY')) ;
  WSTACK_KEY = %str(getenv('WSTACK_KEY')) ;
end-proc;
