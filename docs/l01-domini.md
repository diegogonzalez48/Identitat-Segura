# L1 · El domini

!!! abstract "En 1 minut"
    El domini és la llista de persones i grups de l'empresa. Tota la resta penja d'aquí, i per això hi ha d'haver **una sola font**: les persones es creen i es desactiven al domini, i enlloc més.

!!! note "Què s'ha provat"
    Els guions de Windows s'han analitzat amb PSScriptAnalyzer, però **no s'han executat en un Windows Server**. La resta del curs s'ha provat amb un domini **Samba**, que parla el mateix LDAP. Assaja aquesta
    lliçó abans de portar-la a classe.

Els fitxers són a [`exemples/windows`](https://github.com/diegogonzalez48/Identitat-Segura/tree/main/exemples/windows).

## 1 · Nom i adreça

```powershell
Rename-Computer dc01 -Restart
```

```powershell
$if = (Get-NetAdapter -Physical | Where-Object Status -eq Up)[0].ifIndex
New-NetIPAddress -InterfaceIndex $if -IPAddress 10.10.10.10 -PrefixLength 24 -DefaultGateway 10.10.10.1
Set-DnsClientServerAddress -InterfaceIndex $if -ServerAddresses 127.0.0.1
```

## 2 · El domini

```powershell
--8<-- "exemples/windows/01-domini.ps1"
```

Reinicia sol. Si ja tens el `dc01` de 0374, salta't els passos 1 i 2.

## 3 · Persones, grups i compte de servei

```powershell
.\02-persones.ps1
```

Crea quatre carpetes dins d'`Empresa`:

| Carpeta | Què hi va |
| --- | --- |
| `Persones` | Els comptes de la gent. Keycloak **només** mira aquí |
| `Grups` | Els grups `g-…`, que són els que donen permisos |
| `Serveis` | `svc-keycloak`, el compte amb què Keycloak llegeix el domini |
| `Baixes` | On van els comptes de qui ha marxat, **l'endemà** de la baixa |

El guió escriu les contrasenyes inicials, a l'atzar. Copia-les ara: no es tornen a veure.

!!! warning "Canviar la contrasenya el primer dia"
    Els comptes es creen amb «ha de canviar la contrasenya». S'ha de fer **en un Windows del domini**, abans d'anar a Keycloak. Keycloak només té permís de lectura i no la pot canviar. Si no tens cap
    Windows client: `Set-ADUser marta.puig -ChangePasswordAtLogon $false`, només al laboratori.

## 4 · Els noms

```powershell
Add-DnsServerResourceRecordA -ZoneName empresa.lab -Name sso -IPv4Address 10.10.10.30
'intranet', 'tiquets' | ForEach-Object { Add-DnsServerResourceRecordA -ZoneName empresa.lab -Name $_ -IPv4Address 10.10.10.31 }
```

`sso01` i `web01` han de fer servir `10.10.10.10` com a DNS.

## 5 · Els certificats

Un domini nou de Windows Server 2025 és més estricte amb LDAP que els anteriors. Keycloak envia una contrasenya per comprovar-la, i això ha d'anar xifrat: cal **LDAPS**, i LDAPS vol un certificat.

```powershell
.\03-certificats.ps1
```

L'autoritat de certificats, en una empresa, **no va mai al controlador de domini**: qui la controla pot fabricar identitats. Aquí les ajuntem només per estalviar una màquina.

## Comprova-ho

Des de `sso01`, amb `empresa-ca.crt` copiat:

```bash
sudo dnf install -y openldap-clients
LDAPTLS_CACERT=empresa-ca.crt ldapsearch -LLL -x -W -H ldaps://dc01.empresa.lab \
  -D svc-keycloak@empresa.lab -b OU=Empresa,DC=empresa,DC=lab '(objectClass=user)' sAMAccountName memberOf
```

I sense xifrar, ha de fallar. Aquesta és la resposta del domini de proves:

```text
ldap_bind: Strong(er) authentication required (8)
	additional info: BindSimple: Transport encryption required.
```

!!! danger "🔒 Seguretat: el compte de servei"
    `svc-keycloak` és un usuari normal, sense cap grup. **Mai** l'administrador del domini: la seva contrasenya queda desada a la base de dades de Keycloak, i es pot llegir ([L6](l06-manteniment.md)).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Can't contact LDAP server` al port 636 | `dc01` encara no té certificat | Espera uns minuts o reinicia'l |
| `certificate verify failed` | Has posat l'adreça i no el nom | `ldaps://dc01.empresa.lab` |
| `Invalid credentials` amb la contrasenya bona | El compte ha de canviar-la | El requadre d'aquí dalt |

??? question "Repte"
    Fes un grup `g-direccio` amb l'Anna, i comprova amb `ldapsearch` que surt al seu `memberOf`.
