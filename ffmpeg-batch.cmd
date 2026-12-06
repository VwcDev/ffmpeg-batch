@echo off
setlocal EnableExtensions

:: ffmpeg-batch.cmd <preset> <folder>
:: Converts every video/audio file in a folder with ffmpeg.
:: Output goes to <folder>\converted, originals are never touched.
::
:: presets:
::   mp4        any video -> H.264/AAC mp4 (plays everywhere)
::   small      re-encode video at CRF 28 - roughly half the size
::   discord    fit under 10 MB for Discord uploads (2-pass bitrate)
::   mp3        extract audio as 192k mp3
::   gif        video -> 480px 12fps gif
::   720p       downscale to 720p
::
:: needs ffmpeg in PATH:  winget install Gyan.FFmpeg

set "PRESET=%~1"
set "DIR=%~2"
if "%DIR%"=="" goto usage
if not exist "%DIR%\" (
    echo folder not found: %DIR%
    exit /b 1
)
where ffmpeg >nul 2>&1 || (
    echo ffmpeg not found. install it with:  winget install Gyan.FFmpeg
    exit /b 1
)

set "OUT=%DIR%\converted"
if not exist "%OUT%" mkdir "%OUT%"
set /a ok=0, fail=0

for %%f in ("%DIR%\*.mp4" "%DIR%\*.mkv" "%DIR%\*.mov" "%DIR%\*.avi" "%DIR%\*.webm" "%DIR%\*.wmv" "%DIR%\*.flv" "%DIR%\*.m4v" "%DIR%\*.wav" "%DIR%\*.flac" "%DIR%\*.m4a" "%DIR%\*.ogg") do (
    echo [%PRESET%] %%~nxf
    call :conv "%%~f" "%%~nf" "%%~xf"
)

echo.
echo done: %ok% converted, %fail% failed  -^>  %OUT%
exit /b 0

:conv
set "IN=%~1"
set "N=%~2"
set "Q=-hide_banner -loglevel error -y"
set "rc=0"
if /i "%PRESET%"=="mp4"     ffmpeg %Q% -i "%IN%" -c:v libx264 -preset medium -crf 20 -c:a aac -b:a 160k -movflags +faststart "%OUT%\%N%.mp4" || set rc=1
if /i "%PRESET%"=="small"   ffmpeg %Q% -i "%IN%" -c:v libx264 -preset slow -crf 28 -c:a aac -b:a 128k -movflags +faststart "%OUT%\%N%.mp4" || set rc=1
if /i "%PRESET%"=="mp3"     ffmpeg %Q% -i "%IN%" -vn -c:a libmp3lame -b:a 192k "%OUT%\%N%.mp3" || set rc=1
if /i "%PRESET%"=="720p"    ffmpeg %Q% -i "%IN%" -vf "scale=-2:'min(720,ih)'" -c:v libx264 -crf 22 -c:a aac -b:a 128k "%OUT%\%N%_720p.mp4" || set rc=1
if /i "%PRESET%"=="gif"     ffmpeg %Q% -i "%IN%" -vf "fps=12,scale=480:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" "%OUT%\%N%.gif" || set rc=1
if /i "%PRESET%"=="discord" call :discord
if "%rc%"=="0" (set /a ok+=1) else (set /a fail+=1 & echo     failed)
exit /b

:discord
:: target 9.5 MB total, 96k audio
for /f %%d in ('ffprobe -v error -show_entries format^=duration -of csv^=p^=0 "%IN%"') do set "DUR=%%d"
for /f %%b in ('powershell -NoProfile -Command "[math]::Max(100, [int](9.5*8192/[double]'%DUR%') - 96)"') do set "VB=%%b"
ffmpeg %Q% -i "%IN%" -c:v libx264 -preset medium -b:v %VB%k -pass 1 -an -f mp4 NUL || (set rc=1 & exit /b)
ffmpeg %Q% -i "%IN%" -c:v libx264 -preset medium -b:v %VB%k -pass 2 -c:a aac -b:a 96k -movflags +faststart "%OUT%\%N%_discord.mp4" || set rc=1
del ffmpeg2pass-0.log* >nul 2>&1
exit /b

:usage
echo usage: %~n0 ^<mp4^|small^|discord^|mp3^|gif^|720p^> ^<folder^>
exit /b 1
