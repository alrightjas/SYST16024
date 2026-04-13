Import-Module -Name PSDiagnostics
Get-Module -ListAvailable | Import-Module

$module = Get-Module -ListAvailable PSDiagnostics, Dism
Import-Module -ModuleInfo $module

$module 

Import-Module PSDiagnostics -Function Disable-PSTrace, Enable-PSTrace
(Get-Module PSDiagnostics).ExportedFunctions

Import-Module PSDiagnostics -Prefix x -PassThru

get-command -Module PSDiagnostics | Sort-Object Name
(Get-Module PSDiagnostics).ExportedCommands

Enter-PSSession -ComputerName "WIN-1OCJVG8RKKR.jas-dejesus.local" -Credential jas-dejesus.local\Administrator
$session = New-PSSession -ComputerName "WIN-1OCJVG8RKKR.jas-dejesus.local" -Credential jas-dejesus.local\Administrator
Get-Module -ListAvailable -Name AzureAD

Get-Module -ListAvailable -Name NetSecurity

Import-Module -Name 'AzureAD' -UseWindowsPowershell

Import-Module -Name 'ServerManager'
Get-Module -Name 'ServerManager'

Install-Module -Name AzureAD 

Get-Module -Name 'AzureAD'





