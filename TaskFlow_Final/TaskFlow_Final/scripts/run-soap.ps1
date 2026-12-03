. (Join-Path $PSScriptRoot 'maven-common.ps1')
$taskflowJava8 = if ($env:TASKFLOW_JAVA8) { $env:TASKFLOW_JAVA8 } else { Join-Path $env:USERPROFILE '.jdks\corretto-1.8.0_504' }
if (-not (Test-Path (Join-Path $taskflowJava8 'bin\javac.exe'))) { throw 'Configurer TASKFLOW_JAVA8 vers le JDK 8.' }
$env:JAVA_HOME = $taskflowJava8
& $script:TaskFlowMaven -f soa-soap/pom.xml package
if ($LASTEXITCODE -eq 0) { Write-Host 'GlassFish 5 (JDK 8): http://localhost:4848 > Applications > Deploy > soa-soap/target/taskflow-soap.war' }
exit $LASTEXITCODE
