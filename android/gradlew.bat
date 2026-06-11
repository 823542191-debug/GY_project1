@echo off
setlocal

where gradle >NUL 2>NUL
if %ERRORLEVEL%==0 (
  call gradle %*
  exit /b %ERRORLEVEL%
)

set GRADLE_VERSION=8.14.3
set DIST_ROOT=%USERPROFILE%\.gradle\wrapper\dists\gradle-%GRADLE_VERSION%-bin
set GRADLE_HOME=%DIST_ROOT%\gradle-%GRADLE_VERSION%

if not exist "%GRADLE_HOME%\bin\gradle.bat" (
  powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$version='%GRADLE_VERSION%';" ^
    "$distRoot='%DIST_ROOT%';" ^
    "$zip=Join-Path $env:TEMP ('gradle-' + $version + '-bin.zip');" ^
    "$url='https://services.gradle.org/distributions/gradle-' + $version + '-bin.zip';" ^
    "New-Item -ItemType Directory -Force -Path $distRoot | Out-Null;" ^
    "if (!(Test-Path $zip)) { Invoke-WebRequest -Uri $url -OutFile $zip; }" ^
    "Expand-Archive -Path $zip -DestinationPath $distRoot -Force;"
  if %ERRORLEVEL% NEQ 0 exit /b %ERRORLEVEL%
)

call "%GRADLE_HOME%\bin\gradle.bat" %*
exit /b %ERRORLEVEL%
