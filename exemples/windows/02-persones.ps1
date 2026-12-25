#Requires -Modules ActiveDirectory
# Carpetes, grups, persones i el compte de servei. Es pot tornar a executar: el que ja hi és, no ho toca.
param([string]$Csv = "$PSScriptRoot\persones.csv")
$ErrorActionPreference = 'Stop'
$base = (Get-ADDomain).DistinguishedName
$arrel = "OU=Empresa,$base"

function Add-Carpeta([string]$Nom, [string]$On) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$Nom'" -SearchBase $On -SearchScope OneLevel)) {
        New-ADOrganizationalUnit -Name $Nom -Path $On
    }
}
function Get-ClauAtzar {
    # 24 caràcters a l'atzar, amb el generador criptogràfic del sistema.
    $b = [byte[]]::new(18)
    $g = [Security.Cryptography.RandomNumberGenerator]::Create()
    $g.GetBytes($b); $g.Dispose()
    [Convert]::ToBase64String($b)
}
function Add-Compte([hashtable]$Dades, [bool]$CanviaClau) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($Dades.SamAccountName)'") { return }
    $clau = Get-ClauAtzar
    $segura = [Security.SecureString]::new()
    $clau.ToCharArray() | ForEach-Object { $segura.AppendChar($_) }
    New-ADUser @Dades -AccountPassword $segura -Enabled $true -ChangePasswordAtLogon $CanviaClau
    [pscustomobject]@{ Usuari = $Dades.SamAccountName; ContrasenyaInicial = $clau }
}

Add-Carpeta 'Empresa' $base
'Persones', 'Grups', 'Serveis', 'Baixes' | ForEach-Object { Add-Carpeta $_ $arrel }

foreach ($g in 'g-intranet', 'g-tiquets', 'g-sso-admins') {
    if (-not (Get-ADGroup -Filter "Name -eq '$g'")) { New-ADGroup -Name $g -GroupScope Global -Path "OU=Grups,$arrel" }
}

foreach ($p in Import-Csv $Csv) {
    Add-Compte @{
        Name = "$($p.Nom) $($p.Cognom)"; GivenName = $p.Nom; Surname = $p.Cognom; SamAccountName = $p.Usuari
        UserPrincipalName = "$($p.Usuari)@empresa.lab"; EmailAddress = "$($p.Usuari)@empresa.lab"; Path = "OU=Persones,$arrel"
    } $true
    foreach ($g in ($p.Grups -split ';' | Where-Object { $_ })) { Add-ADGroupMember $g -Members $p.Usuari }
}

# El compte amb què Keycloak llegeix el domini: un usuari normal, sense cap grup afegit.
Add-Compte @{
    Name = 'svc-keycloak'; SamAccountName = 'svc-keycloak'; UserPrincipalName = 'svc-keycloak@empresa.lab'
    Path = "OU=Serveis,$arrel"; Description = 'Lectura del domini per a Keycloak'; CannotChangePassword = $true; PasswordNeverExpires = $true
} $false
