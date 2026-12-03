@echo off
setlocal
cd /d "%~dp0"
if not defined TASKFLOW_JAVA8 set "TASKFLOW_JAVA8=%USERPROFILE%\.jdks\corretto-1.8.0_504"
if not defined TASKFLOW_GLASSFISH set "TASKFLOW_GLASSFISH=%USERPROFILE%\Desktop\glassfish-5.0.1\glassfish5"
set "JAVA_HOME=%TASKFLOW_JAVA8%"
set "AS_JAVA=%TASKFLOW_JAVA8%"
call "%TASKFLOW_GLASSFISH%\bin\asadmin.bat" deploy --force=true --contextroot taskflow-soap "%~dp0dist\taskflow-soap.war"
pause
