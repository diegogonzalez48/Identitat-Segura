#Requires -RunAsAdministrator
# dc01, Windows Server 2025: domini empresa.lab. Abans, posa el nom i l'adreça fixa (L1). Reinicia en acabar.
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'DC01') { throw 'Primer canvia el nom: Rename-Computer dc01 -Restart' }
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools | Out-Null
$dsrm = Read-Host 'Contrasenya de recuperació del directori (DSRM)' -AsSecureString
Install-ADDSForest -DomainName 'empresa.lab' -DomainNetbiosName 'EMPRESA' -InstallDns -SafeModeAdministratorPassword $dsrm -Force
