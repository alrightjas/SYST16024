Write-Host "hello world"

Get-ExecutionPolicy -List

Get-Date
Get-Date -format hh:mm:ss

function get-time 
        {
        get-date -format hh:mm
        }
        get-time

Get-Module -ListAvailable

Get-Command -Name *IP*
Get-Command -Module NetTCPIP -Name *IP*
Get-Command

Start-Process notepad.exe
$NotepadProc = Get-Process -Name notepad
$NotepadProc.WaitForExit()
Start-Process win32calc.exe

Get-Process | Get-Member

Update-Help -Verbose -Force -ErrorAction SilentlyContinue

#Display basic info about a cmdlet
Get-Help Format-Table
Get-Help -Name Format-Table
Format-Table -?

#Display basic info one page at a time
help Format-Table
man Format-Table
Get-Help Format-Table | Out-Host -Paging

#Display more infor for a cmdlet
Get-Help Format-Table -Detailed
Get-Help Format-Table -Full

#Display selected parts of a cmdlet by using params
Get-Help Format-Table -Examples
Get-Help Format-Table -Online
Get-Help Format-Table -Parameter *
Get-Help Get-ChildItem -Parameter *
Get-Help Format-Table -Parameter GroupBy

#Display a list of conceptual articles
Get-Help about_*

#Display a list of articles that include a word
Get-Help -Name Remove-NetNeighbor

#Save the help for specified module

$modulename = "FirstModule"
$module = Invoke-Command -ComputerName 192.168.61.10 -ScriptBlock { Get-Module -Name $modulename -ListAvailable}
Save-Help -Module $module -DestinationPath "C:\SavedHelp"