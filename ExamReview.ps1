# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Generate a report showing all fixed drives with volume label, total size, % free space and export to CSV.
# Expected Output: Produce a CSV file of a report showing all fixed drives with volume label, total size, % free space.

$drives = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object `
    VolumeName, `
    @{Name="TotalSize(GB)";Expression={[math]::Round($_.Size / 1GB, 2)}},
    @{Name="FreeSpace(GB)";Expression={[math]::Round($_.FreeSpace / 1GB, 2)}},
    @{Name="PercentFree";Expression={[math]::Round(($_.FreeSpace / $_.Size) * 100, 2)}}

$drives | Export-Csv -Path "C:\Users\Administrator\Downloads\DriveReport.csv" -NoTypeInformation

$drives

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: List all local user profiles, profile size, last used date and export to a report.
# Expected Output: A report showing all local user profiles, profile size, last used date.

$profiles = Get-CimInstance Win32_UserProfile |
    Where-Object {$_.LocalPath -and -not $_.Special} |
    ForEach-Object {
        $path = $_.LocalPath

        $size = if (Test-Path $path) {
            (Get-ChildItem -Path $path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        } else {
            0
        }

        [PSCustomObject]@{
            UserName = $path
            SizeGB = [math]::Round($size / 1GB, 2)
            LastUsed = $_.LastUseTime
        }
    }

$profiles

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Display all running services, startup type, and service account, export result to CSV
# Expected Output: Export a CSV file showing all running services, startup type, and service account.

$services = Get-CimInstance Win32_Service |
    Where-Object {$_.State -eq "Running"} |
    Select-Object `
    Name, `
    DisplayName, `
    StartMode, `
    StartName

$services | Export-Csv -Path "C:\Users\Administrator\Downloads\ServicesReport.csv" -NoTypeInformation
$services

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Extract the most recent 5 system event log errors and save them to a text file.
# Expected Output: Have a text file that contains the most recent 5 system event log errors.

Get-WinEvent -LogName System -MaxEvents 50 |
    Where-Object {$_.LevelDisplayName -eq "Error"} |
    Select-Object -First 5 TimeCreated, Id, ProviderName, Message |
    Out-File -FilePath "C:\Users\Administrator\Downloads\SystemErrors.txt"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Retrieve installed applications and versions from the registry and export the list.
# Expected Output: Export a CSV file showing installed applications and their versions.

$paths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$apps = foreach ($path in $paths) {
    Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName } |
        Select-Object DisplayName, DisplayVersion
}

$apps | Sort-Object DisplayName | Export-Csv -Path "C:\Users\Administrator\Downloads\InstalledApps.csv" -NoTypeInformation

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Enumerate members of the local Administrators group and save result to a file.
# Expected Output: A text file that lists all members of the local Administrators group. (maybe do PSSession to get this info from a remote computer)

Get-LocalGroupMember -Group "Administrators" |
    Select-Object Name, ObjectClass, PrincipalSource |
    Out-File -FilePath "C:\Users\Administrator\Downloads\AdminGroupMembers.txt"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Capture CPU usage, available ,memory and disk usage at execution time and log results.
# Expected Output: A report showing CPU usage, available memory, and disk usage at the time of execution.

$cpu = (Get-Counter '\Processor(_Total)\% Processor Time').CounterSamples.CookedValue
$memory = Get-CimInstance Win32_OperatingSystem 
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" 

$result = [PSCustomObject]@{
    Timestamp = Get-Date
    CPUUsage = [math]::Round($cpu, 2)
    FreeMemory_MB = [math]::Round($memory.FreePhysicalMemory / 1024,2)
    TotalMemory_MB = [math]::Round($memory.TotalVisibleMemorySize / 1024,2)
    DiskFree_GB = [math]::Round(($disk | Measure-Object FreeSpace -Sum).Sum / 1GB, 2)
    DiskTotal_GB = [math]::Round(($disk | Measure-Object Size -Sum).Sum / 1GB, 2)
}

$result

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create a structured folder hierarchy with different access levels for multiple groups.
# Expected Output: A folder structure with appropriate permissions set for different groups.

$base = "C:\CompanyData"

New-Item -ItemType Directory -Path $base -Force
$folders = @("HR", "Finance", "IT", "Sales") 

foreach ($folder in $folders) {
    $path = Join-Path $base $folders
    New-Item -ItemType Directory -Path $path -Force

    icacls $path /inheritance:r

    icacls $path /grant "HRGroup:R" /grant "FinanceGroup:R" /grant "ITGroup:F" /grant "SalesGroup:M"
}

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Retrieve and report NTFS permissions for a specified folder and its subfolders.
# Expected Output: A report showing NTFS permissions for the specified folder and its subfolders.

$target = "C:\CompanyData"
Get-ChildItem -Path $target -Recurse -ErrorAction SilentlyContinue |
Where-Object { $_.FullName -ne $null } |
ForEach-Object {
    try {
        $acl = Get-Acl $_.FullName
        foreach ($access in $acl.Access) {
            [PSCustomObject]@{
                Path = $_.FullName
                Identity = $access.IdentityReference
                AccessType = $access.AccessControlType
                Rights = $access.FileSystemRights
            }
        }
    } catch {
        Write-Warning "Failed to get ACL for $_.FullName"
    }
} | Export-Csv -Path "C:\Users\Administrator\Downloads\PermissionsReport.csv" -NoTypeInformation

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Identify files older than X days in a directory and log what would be removed. (No deletion)
# Expected Output: A report showing files older than X days in a specified directory.

$path = "C:\Users\Administrator\Documents\SYST16024"
$days = 30
$cutoff = (Get-Date).AddDays(-$days)

Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue |
Where-Object { $_.LastWriteTime -lt $cutoff } |
Select-Object FullName, LastWriteTime |
Out-File -FilePath "C:\Users\Administrator\Downloads\OldFilesReport.txt"

$path = "C:\Users\Administrator\Documents\SYST16024"
$days = 30
$cutoff = (Get-Date).AddDays(-$days)
$output = "C:\Users\Administrator\Downloads\OldFilesReport.txt"

[System.IO.Directory]::EnumerateFiles($path, "*", [System.IO.SearchOption]::AllDirectories) |
ForEach-Object {
    $file = Get-Item $_
    if ($file.LastWriteTime -lt $cutoff) {
        "$($_) $($file.LastWriteTime)"
    }
    } | Out-File -FilePath $output

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Calculate total size of all subfolders within a directory and export results.
# Expected Output: A report showing the total size of each subfolder.

$path = "C:\Users\Administrator\Documents"
Get-ChildItem -Path $path -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $size = (Get-ChildItem -Path $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    [PSCustomObject]@{
        Folder = $_.FullName
        SizeMB = [math]::Round($size / 1MB, 2)
    }
} | Export-Csv -Path "C:\Users\Administrator\Downloads\FolderSizes.csv" -NoTypeInformation

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create function that reads a log file and filters entries based on severity level.
# Expected Output: A report showing that reads a log file and filters entries based on severity level.

Get-WinEvent -LogName System -MaxEvents 100 |
Select-Object TimeCreated, Id, LevelDisplayName, Message |
Out-File -FilePath "C:\Users\Administrator\Downloads\SystemLog.txt"
function Get-LogEntries {
    param (
        [string]$LogFile,
        [string]$Severity
    )

    Get-Content -Path $LogFile -ErrorAction SilentlyContinue |
    Where-Object { $_ -match $Severity } 
}

Get-LogEntries -LogFile "C:\Users\Administrator\Downloads\SystemLog.txt" -Severity "ERROR"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create A function that outputs computer name, OS, Version and uptime.
# Expected Output: A report showing computer information.

function Get-ComputerInfo {
    $os = Get-CimInstance Win32_OperatingSystem
    $uptime = (Get-Date) - $os.LastBootUpTime

    [PSCustomObject]@{
        ComputerName = $env:COMPUTERNAME
        OS = $os.Caption
        Version = $os.Version
        Uptime = [math]::Round($uptime.TotalHours, 2)
    }
}

Get-ComputerInfo

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Detect domain membership and export last applied Group Policy information
# Expected Output: A text file showing domain membership and last applied Group Policy information.

$computer = Get-CimInstance Win32_ComputerSystem
$domainInfo = if ($computer.PartOfDomain) {
    "Domain: $($computer.Domain)"
} else {
    "Workgroup: $($computer.Workgroup)"
}

$gpoInfo = gpresult /r /scope computer 

[PSCustomObject]@{
    DomainStatus = $domainInfo
    GPOResult = $gpoInfo -join "`n"
} | Out-File -FilePath "C:\Users\Administrator\Downloads\DomainGPOInfo.txt"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create a function that accepts a drive letter and return health and free space info
# Expected Output: A report showing drive health and free space information for a specified drive letter.

function Get-DriveInfo {
    param (
        [string]$DriveLetter
    )

    $drive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$DriveLetter'"

    [PSCustomObject]@{
        DriveLetter = $DriveLetter
        SizeGB = [math]::Round($drive.Size / 1GB, 2)
        FreeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
        PercentFree = [math]::Round(($drive.FreeSpace / $drive.Size) * 100, 2)
        Status = $drive.Status
    }
}
Get-DriveInfo -DriveLetter "C:"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Apply or simulate an IE policy (homepage or first-run disable) and confirm via output.
# Expected Output: A report showing the applied IE policy settings.

$policyPath = "HKCU:\Software\Microsoft\Internet Explorer\Main"
Set-ItemProperty -Path $policyPath -Name "Start Page" -Value "https://www.google.com" -Type String -ErrorAction SilentlyContinue
Get-ItemProperty -Path $policyPath | Select-Object "Start Page" 

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Check firewall status, UAC setting and password policy configuration
# Expected Output: A report showing firewall status, UAC setting and password policy configuration.

$firewall = Get-NetFirewallProfile | Select Name, Enabled

$uac = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" |
Select-Object EnableLUA

$passwordPolicy = net accounts

$firewall | Out-File -FilePath "C:\Users\Administrator\Downloads\FirewallStatus.txt"
$uac | Out-File -FilePath "C:\Users\Administrator\Downloads\UACStatus.txt"
$passwordPolicy | Out-File -FilePath "C:\Users\Administrator\Downloads\PasswordPolicy.txt" -Append

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Generate and save resultant policy information using gpresult command to a file.
# Expected Output: A file showing resultant policy information.

gpresult /h "C:\Users\Administrator\Downloads\GPResult.html"

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create a scheduled task that log system uptime and disk space daily
# Expected Output: A scheduled task that logs system uptime and disk space daily.

$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-Command `"Get-Date; (Get-CimInstance Win32_OperatingSystem).LastBootUpTime; Get-PSDrive C 
| Select-Object Free, Used | Out-File 'C:\Users\Administrator\Downloads\DailySystemReport.txt' -Append`""

$trigger = New-ScheduledTaskTrigger -Daily -At 9am

Register-ScheduledTask -TaskName "DailySystemReport" -Action $action -Trigger $trigger -User "SYSTEM" -RunLevel Highest

#Unregister-ScheduledTask -TaskName "DailySystemReport" -Confirm:$false

# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Define a DSC configuration that ensures a service is running and a directory exists.
# Expected Output: A DSC configuration that ensures a service is running and a directory exists.

Install-Module -Name PSDesiredStateConfiguration -Repository PSGallery -Force -ErrorAction SilentlyContinue

Configuration EnsureServiceAndDirectory {
    Import-DscResource -ModuleName PSDesiredStateConfiguration

    Node localhost {
        Service MyService {
            Name = "Spooler"
            State = "Running"
            StartupType = "Automatic"
        }

        File MyDirectory {
            DestinationPath = "C:\MyImportantData"
            Type = "Directory"
            Ensure = "Present"
        }
    }
}

EnsureServiceAndDirectory
Start-DscConfiguration -Path .\EnsureServiceAndDirectory -Wait -Verbose -Force
