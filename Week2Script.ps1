Get-Process
$process = Get-Process
$processes

Get-Process | Where-Object {$_.CPU -gt 5000}
Get-Process | Sort-Object WorkingSet64 -Descending

$total = 2 + 2
$total
$total | Get-Member

$num1 = 2
$num2 = 2
$total = $num1 + $num2
$total

$num1='2'
$num2='2'
$total = $num1 + $num2
$total

[int]$num1='2'
[int]$num2='2'
$total = $num1 + $num2
$total

$stringReturn = $total.ToString()
$total | Get-Member

$literal = 'Two plus one equals: $(1+2)'
$literal
$escaped = "Two plus one equals: $(1+2)" 
$escaped
Write-Host '$escaped'
Write-Host "$escaped"

Get-ChildItem env:
$env:COMPUTERNAME
$env:USERNAME

$path = Read-Host -Prompt 'Please enter the file path you wish to scan for large files...'
$rawFileData = Get-ChildItem -Path $path -Recurse
$largeFiles = $rawFileData | Where-Object{$_.Length -gt 100MB}
$largeFilesCount = $largeFiles | Measure-Object | Select-Object -ExpandProperty Count
Write-Host "You have $largeFilesCount large file(s) in $path"

#Array Lecture
$data = @(1,2,3,4,5)
$data
$data[1..3]

$fruit = @('Apples','Oranges','Bananas')
$fruit

$data = @()
$data.count

$data = @('Zero', 'One', 'Two', 'Three')
$data.count

$data[0]
$data[0,2,3]
$data[1..3]
$data[-1]

$data = @('Zero', 'One', 'Two', 'Three')
$data[2] = 'Second'
$data

$data = @('Zero', 'One', 'Two', 'Three')
$data | ForEach-Object {"Item: [$PSItem]"}

$data = @(
    [pscustomobject]@{FirstName='Kevin';LastName='Marquette'}
    [PSCustomObject]@{
        FirstName = 'John'
        LastName='Doe'
    }
)
$data[0].FirstName = 'Jay'
$data

$data = @(
    [pscustomobject]@{FirstName='Kevin';LastName='Marquette'}
    [PSCustomObject]@{
        FirstName = 'John'
        LastName='Doe'
    }
)

$data | ForEach-Object {$_.LastName}
$data.LastName

$data = @(1,2,3,4)
$data -join '-'

$data = @('red','green','blue')
$data -contains 'green'
$data -eq 'green'
$data -ne 'green'

$first = @(
    'Zero'
    'One'
)

$second = @(
    'Two'
    'Three'
)

$first += 'Two, Three'
$first + $second

[int[]] $numbers = 1,2,3
$numbers

$myarray = [System.Collections.ArrayList]::new()
[void]$myArray.Add('Value')
$myarray

Get-Service -ServiceName 'BITS' | Get-Member

Get-Service | Get-Member -MemberType Property

Get-Service -ServiceName 'BITS' | Select-Object -Property 'StartType'

Get-Service | Get-Member -MemberType 'AliasProperty'

$Svc = Get-Service -ServiceName 'BITS'
$Svc.Name
$Svc.RequiredServices

Get-Service | Get-Member -MemberType 'Method'

Get-Service -ServiceName * | Select-Object -Property 'Status','DisplayName' |
Sort-Object -Property 'Status' -Descending

Get-Service * | Select-Object -Property 'Status','DisplayName' |
    Where-Object -FilterScript {$_.Status -eq 'Running' -and $_.DisplayName -like "Windows*"} |
        Sort-Object -Property 'DisplayName' -Descending |
            Format-Table -AutoSize

Get-Service * | Select-Object -Property 'Status','DisplayName' |
    Where-Object -FilterScript {$_.Status -eq 'Running' -and $_.DisplayName -like "Windows*"} |
        Sort-Object -Property 'DisplayName' -Descending | Measure-Object

Get-Service * | Select-Object -Property 'Status','DisplayName' |
    Where-Object -FilterScript {$_.Status -eq 'Running' -and $_.DisplayName -like "Windows*"} |
        Sort-Object -Property 'DisplayName' -Descending | Measure-Object | Select-Object -Property 'Count'

Get-Service * | Select-Object -Property 'Status','DisplayName' |
    Where-Object -FilterScript {$_.DisplayName -Like "Windows*" -and $_.Status -eq 'Running'} |
        Sort-Object -Property 'DisplayName' -Descending | Measure-Object | Select-Object -Property 'Count'

Get-Service -ServiceName * | Where-Object {$_.DisplayName -Like "Windows*" -and $_.Status -eq 'Running'} |
    ForEach-Object {
        Write-Host -ForegroundColor 'Yellow' $_.DisplayName "is running"
    }

Enter-PSSession -ComputerName "WIN-1OCJVG8RKKR.jas-dejesus.local" -Credential jas-dejesus.local\Administrator

$A = 'WIN-1OCJVG8RKKR.jas-dejesus.local'
$B = 'Client1161.jas-dejesus.local'

$ProcA = Invoke-Command -ComputerName $A -ScriptBlock {Get-Process -Name *}
$ProcB = Invoke-Command -ComputerName $B -ScriptBlock {Get-Process -Name *}

Compare-Object -ReferenceObject $ProcA -DifferenceObject $ProcB

$CarHashtable = @{
    Brand = 'Ford'
    Style = 'Truck'
    Model = 'F-150'
    Color = 'Red'
    Drivetrain = '4x4'
}
#$CarObject = New-Object -TypeName psobject -Property $CarHashtable
#$CarObject = [PSCustomObject]$CarHashtable
#$CarObject | Add-Member -MemberType NoteProperty -Name 'Year' -Value '2010'
$CarObject.psobject.Properties.Remove('Drivetrain')
$CarObject

$Svc = Get-Service -ServiceName 'BITS'
$Svc.Stop()
$Svc.Refresh()
$Svc.Status

$Svc = Get-Service -ServiceName 'BITS'
$Svc.Start()
$Svc.Refresh()
$Svc.Status

Get-Process
Get-Process | Sort-Object Id

Get-Process notepad
Get-Process notepad | stop-process

$string = Write-Output 'Hello, World'
$string | Get-Member

Get-Service -Name audiosrv
Restart-Service -Name audiosrv
Get-Service -Name Audiosrv | Restart-Service -PassThru | Stop-Service

Get-Help -Name Test-Connection -Full

Get-Content -Path C:\Example.txt | ForEach-Object
{[PSCustomObject]@{
    ComputerName = $PSItem
} | Test-Connection}