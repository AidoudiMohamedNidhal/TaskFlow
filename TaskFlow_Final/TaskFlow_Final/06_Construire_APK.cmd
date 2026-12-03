@echo off
setlocal
cd /d "%~dp0mobile"
if not defined TASKFLOW_FLUTTER set "TASKFLOW_FLUTTER=%USERPROFILE%\Downloads\flutter_windows_3.47.5-stable\flutter"
if not defined TASKFLOW_JAVA21 set "TASKFLOW_JAVA21=%USERPROFILE%\.jdks\jbr-21.0.11"
set "JAVA_HOME=%TASKFLOW_JAVA21%"
set "GRADLE_OPTS=-Dorg.gradle.java.home=%TASKFLOW_JAVA21%"
call "%TASKFLOW_FLUTTER%\bin\flutter.bat" pub get
if errorlevel 1 goto failed
call "%TASKFLOW_FLUTTER%\bin\flutter.bat" build apk --debug
if errorlevel 1 goto failed
echo APK: mobile\build\app\outputs\flutter-apk\app-debug.apk
pause
exit /b
:failed
echo Build failed. Read the first error above.
pause
exit /b 1
