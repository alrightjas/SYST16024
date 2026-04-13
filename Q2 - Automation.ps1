# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create a scheduled task that log system uptime and disk space daily and another that outputs computer information to a csv file.
# Expected Output: A scheduled task that logs system uptime and disk space daily and a csv file containing computer information.

$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-Command `"Get-Date; (Get-CimInstance Win32_OperatingSystem).LastBootUpTime; 
Get-PSDrive C | Select-Object Free, Used | Out-File 'C:\Users\Administrator\Downloads\DailyDiskCheck.txt' -Append`""

# pipelined actions that log system uptime and disk space daily

$trigger = New-ScheduledTaskTrigger -Daily -At 9am

# sets trigger to run daily at 9am

Register-ScheduledTask -TaskName "DailyDiskCheck" -Action $action -Trigger $trigger -User "SYSTEM" -RunLevel Highest

# registers the scheduled task to run with highest privileges under the SYSTEM account

function Get-ComputerInfo {
    $os = Get-CimInstance Win32_OperatingSystem
    $uptime = (Get-Date) - $os.LastBootUpTime

# states $os variable to get operating system information and $uptime variable to calculate system uptime

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        OS = $os.Caption
        Version = $os.Version
        Uptime = [math]::Round($uptime.TotalHours, 2)
    }

# creates a custom object with computer name, operating system, version, and uptime in hours

}

Get-ComputerInfo | Export-Csv -Path "C:\Users\Administrator\Downloads\SystemHealth.csv" -NoTypeInformation

# calls the Get-ComputerInfo function and exports the output to a csv file without type information