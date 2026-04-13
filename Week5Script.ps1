Enter-PSSession -ComputerName "WIN-1OCJVG8RKKR.jas-dejesus.local" -Credential jas-dejesus.local\Administrator

$path="OU=IT,DC=jas-dejesus,DC=local"
$username="ITclassuser"
$count=1..10 
foreach ($i in $count)
{New-ADUser -Name $username$i -Path $path -Enabled $True -ChangePasswordAtLogon $True `
-AccountPassword (ConvertTo-SecureString "P@ssw0rd1!" -AsPlainText -force) -passThru }

Get-ADDefaultDomainPasswordPolicy

Get-ADOrganizationalUnit -Filter * | Select DistinguishedName

$path="OU=IT,DC=jas-dejesus,DC=local"
$username=Read-Host "Enter Name"
$n=Read-Host "Enter Number"
$count=1..$n 
foreach ($i in $count) {
    New-AdUser -Name $username$i -Path $path -Enabled $True -ChangePasswordAtLogon $true `
    -AccountPassword (ConvertTo-SecureString "P@ssw0rd" -AsPlainText -Force) -PassThru
}

New-NetIPAddress `
-InterfaceAlias "Ethernet 2" `
-PrefixLength 24 `
-IPAddress 192.168.200.10

New-NetNat `
-Name InternalNAT `
-InternalIPInterfaceAddressPrefix 192.168.200.0/24

$ADUsers = Import-csv 'C:\Users\Administrator\Downloads\Lab5(Sheet1).csv'

foreach ($User in $ADUsers)
{
    $Username = $User.username
    $Password = $User.password
    $Lastname = $User.lastname
    $Department = $User.department
    $OU = $User.ou

    if (Get-ADUser -F {SamAccountName -eq $username})
    {
        Write-Warning "A user account $username exists in the Active Directory"
    }
    else {
        New-ADUser `
        -SamAccountName $username `
        -Name "$firstname $lastname" `
        -GivenName $firstname `
        -Surname $lastname `
        -Enabled $true `
        -ChangePasswordAtLogon $true `
        -DisplayName "$firstname $lastname" `
        -Department $Department `
        -Path $OU `
        -AccountPassword (ConvertTo-SecureString $Password -AsPlainText -Force)

    }
}

Copy-Item "C:\Users\Administrator\Downloads\Lab5-2(Sheet1).csv" -Destination "C:\Users\Administrator\Downloads" -ToSession $session

$session = New-PSSession -ComputerName "WIN-1OCJVG8RKKR.jas-dejesus.local" -Credential jas-dejesus.local\Administrator

Get-Command New-AdGroup -Syntax

New-ADGroup "Group Name"

New-ADGroup "Quality" -Path "OU=IT, DC=jas-dejesus, DC=local" -GroupCategory Security -GroupScope Global -PassThru -Verbose

Remove-ADGroup -Identity Quality

Add-AdGroupMember -Identity Quality -Members E.Archeron, S.Fane
Get-ADGroupMember -Identity Quality
Add-ADGroupMember -Identity Quality -Members Client1161$
"Managers","Quality" | Add-ADGroupMember -Members `
(Read-Host -Prompt "Enter Username")
Import-CSV "C:\Users\Administrator\Downloads\Lab5-2(Sheet1).csv" -Header users | ForEach-Object {Add-AdGroupMember -Identity "Quality" -members $_.users}
Set-ADGroup -Identity "Quality" -GroupScope Universal
Get-ADGroupMember "Quality" | Get-ADUser | ForEach-Object {Add-ADGroupMember -Identity "QualityControl" -Members $_}

Remove-ADGroupMember -Identity Quality -Members S.Fane
Import-CSV "C:\Users\Administrator\Downloads\Lab5-2(Sheet1).csv" -Header users | ForEach-Object {Remove-AdGroupMember -Identity "Quality" -members $_.users}
Get-ADUser -Identity K.Fisher -Properties MemberOf | ForEach-Object {
    $_.MemberOf | Remove-ADGroupMember -Members $_.DistinguishedName -Confirm:$false
}

Install-Module -Name ImportExcel

Import-Excel "C:\Users\Administrator\Downloads\Lab5-3.xlsx" -OutVariable Fruit

Get-Process |
Export-Excel -Path "C:\Users\Administrator\Downloads\Lab5-3.xlsx" `
-WorksheetName "Processes" `
-TableName "ProcessesTable" `
-AutoSize

Import-Excel "C:\Users\Administrator\Downloads\Lab5-3.xlsx" -WorksheetName "Processes" -ImportColumns @(1,46,12,6) -StartRow 1 -EndRow 7

Get-Process | Export-Excel C:\Users\Administrator\Downloads\ProcessList.xlsx

$People = @(
    [PSCustomObject]@{Name = "Jeremy"; City = "Loxahatchee"}
    [PSCustomObject]@{Name = "Mike"; City = "Apex"}
    [PSCustomObject]@{Name = "Kevin"; City = "Cary"}
    [PSCustomObject]@{Name = "Phil"; City = "Holly Springs"}
)

$People | Export-Excel C:\Users\Administrator\Downloads\Lab5-3.xlsx -Append -WorksheetName "People"

$People | Export-Excel C:\Users\Administrator\Downloads\Lab5-3.xlsx -Append -WorksheetName "PeopleFormatted" -TableStyle Medium16 -Title "Demo of Table Formatting" -TitleBold

$data = @(
    [PSCustomObject]@{Item = "Oranges"; TotalSold = "60"}
    [PSCustomObject]@{Item = "Lemons"; TotalSold = "48"}
    [PSCustomObject]@{Item = "Apples"; TotalSold = "71"}
    [PSCustomObject]@{Item = "Blueberries"; TotalSold = "51"}
    [PSCustomObject]@{Item = "Kiwis"; TotalSold = "32"}
    [PSCustomObject]@{Item = "Grapes"; TotalSold = "11"}
    [PSCustomObject]@{Item = "Melos"; TotalSold = "21"}
    [PSCustomObject]@{Item = "Strawberries"; TotalSold = "79"}
    [PSCustomObject]@{Item = "Pineapples"; TotalSold = "68"}
    [PSCustomObject]@{Item = "Avocados"; TotalSold = "28"}
)

$data

$ChartData = New-ExcelChartDefinition -XRange Item -YRange TotalSold -ChartType ColumnClustered -Title "Total Fruit Sales"

$data | Export-Excel C:\Users\Administrator\Downloads\Lab5-3.xlsx -Append -WorksheetName "FruitSalesChart" -ExcelChartDefinition $ChartData -AutoNameRange -Show -Title "Fruit Sales"

$ExcelPkg = Open-ExcelPackage -Path "C:\Users\Administrator\Downloads\Lab5-3.xlsx"
$ExcelPkg

$WorkSheet = $ExcelPkg.Workbook.Worksheets["PeopleFormatted"].Cells
$WorkSheet[3,1].Value = "Robert"
$WorkSheet[3,1] | select Value

Close-ExcelPackage $ExcelPkg

$PSVersionTable