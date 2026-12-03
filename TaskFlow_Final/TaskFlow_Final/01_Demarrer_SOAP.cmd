@echo off
setlocal
cd /d "%~dp0"
if not defined TASKFLOW_JAVA8 set "TASKFLOW_JAVA8=%USERPROFILE%\.jdks\corretto-1.8.0_504"
if not defined TASKFLOW_GLASSFISH set "TASKFLOW_GLASSFISH=%USERPROFILE%\Desktop\glassfish-5.0.1\glassfish5"
if not exist "%TASKFLOW_JAVA8%\bin\java.exe" goto missing
if not exist "%TASKFLOW_GLASSFISH%\bin\asadmin.bat" goto missing
set "JAVA_HOME=%TASKFLOW_JAVA8%"
set "AS_JAVA=%TASKFLOW_JAVA8%"
call "%TASKFLOW_GLASSFISH%\bin\asadmin.bat" start-domain domain1
echo If domain1 was already running, the port warning is expected.
call "%TASKFLOW_GLASSFISH%\bin\asadmin.bat" list-applications
echo SOAP: http://localhost:8090/taskflow-soap/PlanificationTacheService?Tester
echo If taskflow-soap is absent, run 05_Deployer_SOAP.cmd.
pause
exit /b
:missing
echo Configure TASKFLOW_JAVA8 and TASKFLOW_GLASSFISH. See GUIDE_DEMARRAGE.md.
pause
exit /b 1
