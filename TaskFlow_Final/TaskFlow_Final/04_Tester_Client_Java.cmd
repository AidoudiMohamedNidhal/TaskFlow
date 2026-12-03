@echo off
setlocal
cd /d "%~dp0soa-client"

if not defined TASKFLOW_JAVA8 set "TASKFLOW_JAVA8=%USERPROFILE%\.jdks\corretto-1.8.0_504"

if not exist "%TASKFLOW_JAVA8%\bin\javac.exe" goto missing
if not exist build mkdir build

"%TASKFLOW_JAVA8%\bin\javac.exe" -encoding UTF-8 -sourcepath src -d build Main.java
if errorlevel 1 goto failed

"%TASKFLOW_JAVA8%\bin\java.exe" -cp build Main
pause
exit /b

:missing
echo Configure TASKFLOW_JAVA8. Java 8 is required.
:failed
pause
exit /b 1