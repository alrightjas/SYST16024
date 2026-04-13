# Author: Jas De Jesus
# StudentID: 991561161
# Date: April 13, 2026
# Purpose: Create a function hat lists all local disks with size and free space then export it to a csv file while also
# creating a directory structure C:\Exam\SecureData with HR and IT folders and setting permissions.
# Expected Output: A csv file with drive information and a directory structure with appropriate permissions.

function Get-DriveInfo {
    param (
        [string]$DriveLetter
    )

# retrieves information about a specific drive based on the provided drive letter

    $drive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$DriveLetter'"

    [PSCustomObject]@{
        DriveLetter = $DriveLetter
        SizeGB = [math]::Round($drive.Size / 1GB, 2)
        FreeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
        PercentFree = [math]::Round(($drive.FreeSpace / $drive.Size) * 100, 2)
        Status = $drive.Status
    }
# creates a custom object with drive letter, size in GB, free space in GB, percentage of free space, and drive status
}
Get-DriveInfo -DriveLetter "C:"| Export-Csv -Path "C:\Users\Administrator\Downloads\DiskReport.csv" -Append
# calls the Get-DriveInfo function for the C: drive and exports the output to a csv file, appending if the file already exists

$base = "C:\Exam\SecureData"

# defines the base directory for the new folder structure

New-Item -ItemType Directory -Path $base -Force
$folders = @("HR", "IT") 

# defines an array of folder names to be created within the base directory

foreach ($folder in $folders) {
    $path = Join-Path $base $folders
    New-Item -ItemType Directory -Path $path -Force

    icacls $path /inheritance:r

    icacls $path /grant "HRGroup:F" /grant "ITGroup:R"
}

# creates the HR and IT folders within the base directory, removes inherited permissions, and sets specific permissions for HRGroup and ITGroup