@echo off
cd /d "%~dp0"
REM Me parametro /auto (to kalei etsi o aytomatismos, AUTOMATION\auto_refresh.ps1):
REM CHORIS pause sto telos, kai epistrefei ton kodiko toy git push. CHoris
REM parametro doyleyei AKRIVOS opos prin (RUN_BOOKMAKERS.bat / diplo klik).
echo Enimerosi GitHub me ta teleytaia dedomena (BetRows)...
echo.

REM ============================================================================
REM  ASFALEIA ZOIS (10/10/2026): to robocopy /MIR me ADEIA pigi SVINEI ton
REM  proorismo. Otan o fetcher den katevase tipota (sfalma diktyoy, Cloudflare,
REM  miden agones sto parathyro) o fakelos output emene adeios, kai ayto to
REM  script metefere to keno sto betrows-app\live -> CHATHIKAN OLA TA LINES.
REM  Apo edo kai pera: an i pigi den echei index.json, DEN aggizoyme ton
REM  proorismo. Kalytera palia dedomena para kanena.
REM ============================================================================
set "ST_OK=0"
set "SB_OK=0"
if exist "C:\SOCCER_BETROWS\betrows-fetcher\output\index.json" set "ST_OK=1"
if exist "C:\SOCCER_BETROWS\betrows-fetcher\output-superbet\index.json" set "SB_OK=1"
if "%ST_OK%"=="0" echo PROSOCHI: o fakelos output (Stoiximan) einai adeios - DEN peirazoyme to live.
if "%SB_OK%"=="0" echo PROSOCHI: o fakelos output-superbet einai adeios - DEN peirazoyme to live-superbet.
echo.

REM 0) SYMPIESI (2026-10-10): apo kathe agona kratame MONO tis agores Over/Under
REM    (onoma, grammi, apodosi) - oti diavazei i selida. Ta archeia tis Stoiximan
REM    peftoyn apo ~270 KB se ~20 KB, allios to apothetirio foyskonei ~1.5 MB se
REM    kathe push (me ananeosi kathe ora: ~1 GB ton mina). I selida vgazei AKRIVOS
REM    ta idia (elegmeno se oles tis grammes, sure kai middles).
if "%ST_OK%"=="1" python "C:\SOCCER_BETROWS\betrows-fetcher\compact_live.py" "C:\SOCCER_BETROWS\betrows-fetcher\output"
if "%SB_OK%"=="1" python "C:\SOCCER_BETROWS\betrows-fetcher\compact_live.py" "C:\SOCCER_BETROWS\betrows-fetcher\output-superbet"
echo.

REM 1) Antigrafi ton live Stoiximan JSONs apo ton fetcher sto betrows-app\live
REM    (etsi doyleyei kai i topiki provoli index.html me ta idia dedomena)
if not exist "C:\SOCCER_BETROWS\betrows-app\live" mkdir "C:\SOCCER_BETROWS\betrows-app\live"

REM 1b) PRIN antikatastathoyn ta lines: kratame antigrafo ton PROIGOYMENON sto
REM     live-prev. Apo ekei diavazei to index.html ti metatopoisi grammis/apodosis
REM     (deichnei dipla sto pill STOIXIMAN poso itan to line kai ti nea timi).
REM     Ginetai MONO an o fetcher echei ontos nea/allagmena archeia (robocopy /L =
REM     dokimi choris antigrafi), oste deytero treximo toy bat na mi svinei to
REM     pragmatiko proigoymeno stigmiotypo.
if "%ST_OK%"=="0" goto skip_stoiximan
robocopy "C:\SOCCER_BETROWS\betrows-fetcher\output" "C:\SOCCER_BETROWS\betrows-app\live" /L /MIR /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 1 (
  if not exist "C:\SOCCER_BETROWS\betrows-app\live-prev" mkdir "C:\SOCCER_BETROWS\betrows-app\live-prev"
  robocopy "C:\SOCCER_BETROWS\betrows-app\live" "C:\SOCCER_BETROWS\betrows-app\live-prev" /MIR /NFL /NDL /NJH /NJS >nul
)

robocopy "C:\SOCCER_BETROWS\betrows-fetcher\output" "C:\SOCCER_BETROWS\betrows-app\live" /MIR /NFL /NDL /NJH /NJS >nul
:skip_stoiximan

REM 1c) TO IDIO ROTATION GIA TI SUPERBET: output-superbet -> live-superbet, me
REM     antigrafo toy proigoymenoy sto live-superbet-prev (apo ekei diavazei i
REM     selida ti metatopisi grammis ANA ETAIREIA). An den echei trexei pote o
REM     fetch_superbet.py, o fakelos den yparchei kai to vima parakamptetai.
REM     PROSOCHI: to "if errorlevel 1" menei se PROTO epipedo (ochi mesa se alli
REM     parenthesi) - idio motivo me to 1b parapano, oste na diavazetai i timi
REM     TIN ORA poy trechei i grammi kai ochi otan ginetai parse to mplok.
if "%SB_OK%"=="0" goto :no_superbet
if not exist "C:\SOCCER_BETROWS\betrows-fetcher\output-superbet" goto :no_superbet
if not exist "C:\SOCCER_BETROWS\betrows-app\live-superbet" mkdir "C:\SOCCER_BETROWS\betrows-app\live-superbet"
robocopy "C:\SOCCER_BETROWS\betrows-fetcher\output-superbet" "C:\SOCCER_BETROWS\betrows-app\live-superbet" /L /MIR /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 1 (
  if not exist "C:\SOCCER_BETROWS\betrows-app\live-superbet-prev" mkdir "C:\SOCCER_BETROWS\betrows-app\live-superbet-prev"
  robocopy "C:\SOCCER_BETROWS\betrows-app\live-superbet" "C:\SOCCER_BETROWS\betrows-app\live-superbet-prev" /MIR /NFL /NDL /NJH /NJS >nul
)
robocopy "C:\SOCCER_BETROWS\betrows-fetcher\output-superbet" "C:\SOCCER_BETROWS\betrows-app\live-superbet" /MIR /NFL /NDL /NJH /NJS >nul
:no_superbet

REM 1d) AYTOMATI archeiothetisi ton betrows/lines/apodoseon ana imera agonon sto
REM     betrows-app\lines-archive (mikra JSON, ~700KB/imera). Apo ekei ta
REM     diavazei MONI TIS i results.html - den metakinei o christis kanena archeio.
python "C:\SOCCER_BETROWS\betrows-fetcher\archive_lines.py" --book stoiximan
python "C:\SOCCER_BETROWS\betrows-fetcher\archive_lines.py" --book superbet

REM 2) Antigrafi vasikon archeion + live fakeloy + emblems (crests) mesa sto local git repo
copy /Y "C:\SOCCER_BETROWS\betrows-app\data.json" "data.json" >nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\index.html" "index.html" >nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\crest-map.json" "crest-map.json" >nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\league-crest-map.json" "league-crest-map.json" >nul 2>nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\team-map.json" "team-map.json" >nul 2>nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\results.html" "results.html" >nul 2>nul
copy /Y "C:\SOCCER_BETROWS\betrows-app\results-archive.json" "results-archive.json" >nul 2>nul
REM Diaitites epomenon agonon (fetch_referees.py, 2026-12-02) - gia to "i" tis seiras agona.
copy /Y "C:\SOCCER_BETROWS\betrows-app\referees.json" "referees.json" >nul 2>nul
REM Idios kanonas kai pros to repo: an to live einai adeio, den svinoyme o,ti
REM einai idi anevasmeno sto GitHub.
if not exist "C:\SOCCER_BETROWS\betrows-app\live\index.json" goto skip_live_repo
if not exist "live" mkdir "live"
robocopy "C:\SOCCER_BETROWS\betrows-app\live" "live" /MIR /NFL /NDL /NJH /NJS >nul
:skip_live_repo
if not exist "live-prev" mkdir "live-prev"
robocopy "C:\SOCCER_BETROWS\betrows-app\live-prev" "live-prev" /MIR /NFL /NDL /NJH /NJS >nul
REM Ta feeds tis Superbet - i selida ta diavazei apo ta idia onomata fakelon.
if not exist "C:\SOCCER_BETROWS\betrows-app\live-superbet\index.json" goto skip_sb_repo
if not exist "live-superbet" mkdir "live-superbet"
robocopy "C:\SOCCER_BETROWS\betrows-app\live-superbet" "live-superbet" /MIR /NFL /NDL /NJH /NJS >nul
:skip_sb_repo
if exist "C:\SOCCER_BETROWS\betrows-app\live-superbet-prev" (
  if not exist "live-superbet-prev" mkdir "live-superbet-prev"
  robocopy "C:\SOCCER_BETROWS\betrows-app\live-superbet-prev" "live-superbet-prev" /MIR /NFL /NDL /NJH /NJS >nul
)
if not exist "lines-archive" mkdir "lines-archive"
robocopy "C:\SOCCER_BETROWS\betrows-app\lines-archive" "lines-archive" /MIR /NFL /NDL /NJH /NJS >nul
if exist "C:\SOCCER_BETROWS\betrows-app\lines-archive-superbet" (
  if not exist "lines-archive-superbet" mkdir "lines-archive-superbet"
  robocopy "C:\SOCCER_BETROWS\betrows-app\lines-archive-superbet" "lines-archive-superbet" /MIR /NFL /NDL /NJH /NJS >nul
)
if not exist "crests" mkdir "crests"
robocopy "C:\SOCCER_BETROWS\betrows-app\crests" "crests" /MIR /NFL /NDL /NJH /NJS >nul
REM Logotypa etaireion (stoiximan.png / superbet.png) - i selida ta deichnei
REM dipla se kathe onoma bookmaker, opote prepei na anevainoyn ki ayta.
if not exist "bookmakers" mkdir "bookmakers"
robocopy "C:\SOCCER_BETROWS\betrows-app\bookmakers" "bookmakers" /MIR /NFL /NDL /NJH /NJS >nul

REM 3) Commit + push sto GitHub
git add -A
git commit -m "update data %date% %time%"
git push
set "PUSH_RC=%errorlevel%"

echo.
echo Etoimo! I online selida (https://dal-el.github.io/betrows2/) tha enimerothei se 1-2 lepta.
if /i "%~1"=="/auto" exit /b %PUSH_RC%
pause
