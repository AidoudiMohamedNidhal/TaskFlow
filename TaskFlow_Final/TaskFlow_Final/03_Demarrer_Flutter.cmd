@echo off
setlocal
cd /d "%~dp0mobile"
if not defined TASKFLOW_FLUTTER set "TASKFLOW_FLUTTER=%USERPROFILE%\Downloads\flutter_windows_3.47.5-stable\flutter"
if not defined TASKFLOW_JAVA21 set "TASKFLOW_JAVA21=%USERPROFILE%\.jdks\jbr-21.0.11"
set "JAVA_HOME=%TASKFLOW_JAVA21%"
set "GRADLE_OPTS=-Dorg.gradle.java.home=%TASKFLOW_JAVA21%"
if not exist "%TASKFLOW_FLUTTER%\bin\flutter.bat" goto missing
call "%TASKFLOW_FLUTTER%\bin\flutter.bat" pub get
if errorlevel 1 goto failed
call "%TASKFLOW_FLUTTER%\bin\flutter.bat" run
pause
exit /b
:missing
echo Configure TASKFLOW_FLUTTER with your Flutter SDK directory.
:failed
pause
exit /b 1
