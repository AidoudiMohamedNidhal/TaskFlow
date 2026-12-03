@echo off
setlocal
cd /d "%~dp0"
if not defined TASKFLOW_JAVA21 set "TASKFLOW_JAVA21=%USERPROFILE%\.jdks\jbr-21.0.11"
if not exist "%TASKFLOW_JAVA21%\bin\java.exe" goto missing
if not exist "dist\taskflow-rest.jar" goto missing
echo TaskFlow REST: http://localhost:8082/health
echo Swagger: http://localhost:8082/swagger-ui/index.html
echo Keep this window open. Ctrl+C stops REST.
"%TASKFLOW_JAVA21%\bin\java.exe" -cp "dist\taskflow-rest.jar;dist\lib\*" tn.taskflow.rest.TaskFlowApplication
pause
exit /b
:missing
echo Java 17+ or the REST distribution is missing. Configure TASKFLOW_JAVA21.
pause
exit /b 1
