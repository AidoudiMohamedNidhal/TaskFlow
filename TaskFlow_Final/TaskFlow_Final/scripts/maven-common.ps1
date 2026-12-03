$ErrorActionPreference = 'Stop'
$taskflowPreferredJdk = if ($env:TASKFLOW_JAVA21) { $env:TASKFLOW_JAVA21 } else { Join-Path $env:USERPROFILE '.jdks\jbr-21.0.11' }
if (Test-Path (Join-Path $taskflowPreferredJdk 'bin\javac.exe')) { $env:JAVA_HOME = $taskflowPreferredJdk }
if (-not $env:JAVA_HOME -or -not (Test-Path (Join-Path $env:JAVA_HOME 'bin\javac.exe'))) {
    $taskflowJbr = 'C:\Program Files\Android\Android Studio\jbr'
    if (Test-Path (Join-Path $taskflowJbr 'bin\javac.exe')) { $env:JAVA_HOME = $taskflowJbr }
}
$taskflowMavenCommand = Get-Command mvn -ErrorAction SilentlyContinue
if ($taskflowMavenCommand) { $script:TaskFlowMaven = $taskflowMavenCommand.Source }
else {
    $taskflowCandidate = Get-ChildItem 'C:\Program Files\JetBrains' -Filter mvn.cmd -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $taskflowCandidate) { throw 'Maven introuvable. Installer Maven ou IntelliJ IDEA avec son plugin Maven.' }
    $script:TaskFlowMaven = $taskflowCandidate.FullName
}
Set-Location (Split-Path $PSScriptRoot -Parent)
