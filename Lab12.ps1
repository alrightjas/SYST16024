Import-Module ScheduledTasks

$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File C:\Users\Administrator\Downloads\Lab12-2.ps1"
$trigger = New-ScheduledTaskTrigger `
    -Daily `
    -At 10:00AM
Register-ScheduledTask `
    -TaskName "Lab12-2" `
    -Action $action `
    -Description "Run Lab12-2.ps1 daily at 10:00AM"

Import-Module ScheduledTasks
$trigger = New-ScheduledTaskTrigger -At 10:00AM -Daily
$User = "NT AUTHORITY\SYSTEM"
$Action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File C:\Users\Administrator\Downloads\Lab12-2.ps1"

Register-ScheduledTask -TaskName "MonitorGroupMembership" -Trigger $trigger -User $User -Action $Action -RunLevel Highest -Force

msiexec /i "C:\Users\Administrator\Downloads\7z2600-x64.msi"
msiexec /x "C:\Users\Administrator\Downloads\7z2600-x64.msi"

Get-ScheduledTask | Where-Object {$_.Actions -match "PowerShell"}
 
Get-WinEvent -LogName Security -FilterXPath "*[System[(EventID=4740)]]" -MaxEvents 5 | Select-Object TimeCreated, Message
