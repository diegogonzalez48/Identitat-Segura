#Requires -RunAsAdministrator
# L'autoritat de certificats del domini. Amb ella, dc01 obté sol el certificat per a LDAPS.
$ErrorActionPreference = 'Stop'
Install-WindowsFeature ADCS-Cert-Authority -IncludeManagementTools | Out-Null
Install-AdcsCertificationAuthority -CAType EnterpriseRootCA -CACommonName 'Empresa CA' -KeyLength 3072 -HashAlgorithmName SHA256 -ValidityPeriod Years -ValidityPeriodUnits 5 -Force | Out-Null

gpupdate /force | Out-Null
certutil -pulse | Out-Null
New-Item C:\certs -ItemType Directory -Force | Out-Null
certutil -ca.cert C:\certs\empresa-ca.cer | Out-Null
certutil -f -encode C:\certs\empresa-ca.cer C:\certs\empresa-ca.crt | Out-Null
'Porta C:\certs\empresa-ca.crt als servidors Linux.'
'Comprova LDAPS (pot trigar uns minuts, o cal reiniciar): Test-NetConnection dc01.empresa.lab -Port 636'
