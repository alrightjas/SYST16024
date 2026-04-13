Function Test-ValidatePattern {
    [CmdletBinding()]
    Param (
        [ValidatePattern('^\d{8}$')]
        [String]$Digits
    )

    Process {
        Write-Output $Digits
    }
}

Test-ValidatePattern -Digits '1234567'  

Function Test-ValidatePattern {
    [CmdletBinding()]
    Param (
        [ValidatePattern('^\d{8}$',ErrorMessage="Input must be exactly 8 digits.")]
        [String]$Digits
    )

    Process {
        Write-Output $Digits
    }
}

Test-ValidatePattern -Digits '1234567A'  

Function Test-ValidatePattern {
    [CmdletBinding()]
    Param (
        [ValidatePattern('^\d{8}$',ErrorMessage="{0} is not an 8 digit numeric number value fitting the pattern, {1}")]
        [String]$Digits
    )

    Process {
        Write-Output $Digits
    }
}

Test-ValidatePattern -Digits '1234567A'  

Function Test-ValidatePattern {
    [CmdletBinding()]
    Param (
        [ValidatePattern('^NET-\d{8}$',ErrorMessage="{0} is not an 8 digit numeric number value preceded by 'NET-' fitting the pattern, {1}")]
        [String]$ComputerName,
        [ValidateSet('Desktop', 'Laptop', 'Mobile', ErrorMessage="{0} is not one of the allowed devices, {1}")]
        [String]$Type,

        [ValidateScript ({
            $_ -GT (Get-Date)}, ErrorMessage="The expiration date, {0}, is not greater than the current date per the following script: {1}")]
        [DateTime]$ExpirationDate
    )

    Process {
        [PSCustomObject]@{
            "ComputerName" = $ComputerName
            "Type" = $Type
            "ExpirationDate" = $ExpirationDate
        }
    }
}

Test-ValidatePattern -ComputerName 'NET-12345678' -Type 'Desktop' -ExpirationDate (Get-Date).AddDays(30)

Function Get-Computer {
    [CmdletBinding()]
    Param (
        [ValidatePattern('^NET-\d{8}$',ErrorMessage="{0} is not an 8 digit numeric number value preceded by 'NET-' fitting the pattern, {1}")]
        [String]$ComputerName,
        [ValidateSet('Desktop', 'Laptop', 'Mobile', ErrorMessage="{0} is not one of the allowed devices, {1}")]
        [String]$Type,

        [ValidateScript ({
            $_ -GT (Get-Date)}, ErrorMessage="The expiration date, {0}, is not greater than the current date per the following script: {1}")]
        [DateTime]$ExpirationDate
    )

    Process {
        [PSCustomObject]@{
            "ComputerName" = $ComputerName
            "Type" = $Type
            "ExpirationDate" = $ExpirationDate
        }
    }
}

Test-ValidatePattern -ComputerName 'NET-12345678' -Type 'Desktop' -ExpirationDate (Get-Date).AddDays(30)

function Start-Something {
    throw "Bad thing happened"
}

try
{
    Start-Something
}
catch
{
    Write-Output "Something threw and exception"
    Write-Output $_
}

try {
    Start-Something -ErrorAction Stop
}
catch {
    Write-Output "Something threw an exception or used Write-Error"
    Write-Output $_
}

[System.I0.File]::ReadAllText('\\test\no\filefound.log')
function Start-Something {
    throw "Bad thing happened"
}

try
{
    Start-Something
}
catch {
    Write-Output "Ran into an issue: $PSItem"
}

catch {
    Write-Output "Ran into an issue: $($PSItem.ToString())"
}

try {
    Get-Resource
}
catch {
$_.InvocationInfo | Format-List *
}

$PSItem.ScriptStackTrace

try {
    .\Lab11.ps1
}
catch {
    $_.ScriptStackTrace
}

try {
    Get-Resource
}
catch {
    Write-Host "Error msg: $($_.Exception.Message)"
}

try {
    Get-Resource
}
catch {
    Write-Host "Error msg: $($_.Exception.Message)"
    if ($_.Exception.InnerException) {
        Write-Host "Inner exception: $($_.Exception.InnerException.Message)"
    }
}

Start-Something -ErrorAction Stop
try {
    Start-Something -Path $path
}
catch [System.IO.FileNotFoundException]{
    Write-Output "Could not find $path"
}
catch [System.IO.IOException]{
    Write-Output "An IO error occurred with $path"
}

