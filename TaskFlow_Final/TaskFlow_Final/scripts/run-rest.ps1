$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
$taskflowJava = if ($env:TASKFLOW_JAVA21) { Join-Path $env:TASKFLOW_JAVA21 'bin\java.exe' } else { Join-Path $env:USERPROFILE '.jdks\jbr-21.0.11\bin\java.exe' }
if (-not (Test-Path $taskflowJava)) { throw 'Configurer TASKFLOW_JAVA21 vers un JDK Java 17 ou plus recent.' }
& $taskflowJava -cp 'dist\taskflow-rest.jar;dist\lib\*' tn.taskflow.rest.TaskFlowApplication
exit $LASTEXITCODE
