$dc =  "jas-dejesus.local"
$pw = "Boobsicle1!" | ConvertTo-SecureString -AsPlainText -Force
$usr = "$dc\Administrator"
$cred = New-Object System.Management.Automation.PSCredential($usr, $pw)
Add-Computer -DomainName $dc -Credential $cred -Restart -Force

$dc = "jas-dejesus.local"
$pw = "Boobsicle1!" | ConvertTo-SecureString -AsPlainText -Force
$usr = "$dc\Administrator"
$pc = "Client1161"
$creds = New-Object System.Management.Automation.PSCredential($usr, $pw)
Remove-Computer -ComputerName $pc -Credential $creds -Force -Restart

