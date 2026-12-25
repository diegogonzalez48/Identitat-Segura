#Requires -Modules ActiveDirectory
# Baixa d'una persona, part del domini. Després, 05-baixa.sh a sso01. NO la mou de carpeta: això, l'endemà.
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param([Parameter(Mandatory)][string]$Usuari)
$ErrorActionPreference = 'Stop'
$u = Get-ADUser $Usuari -Properties MemberOf
if ($PSCmdlet.ShouldProcess($u.Name, 'Desactivar el compte i treure-li els grups')) {
    # Primer s'apunta el que tenia: si és un error, s'ha de poder desfer.
    $u.MemberOf | Set-Content "$PSScriptRoot\baixa-$Usuari-$(Get-Date -Format yyyyMMdd).txt" -Encoding utf8
    Disable-ADAccount $u
    foreach ($g in $u.MemberOf) { Remove-ADGroupMember $g -Members $u -Confirm:$false }
    Set-ADUser $u -Description "Baixa $(Get-Date -Format yyyy-MM-dd)"
    Get-ADUser $Usuari -Properties Description | Select-Object SamAccountName, Enabled, Description
    'ARA: ./05-baixa.sh a sso01, per tancar les sessions obertes.'
}
