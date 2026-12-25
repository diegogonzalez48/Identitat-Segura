# L2 · Keycloak

!!! abstract "En 1 minut"
    Keycloak serà la porta de tot. Per això es comprova abans d'instal·lar-lo, funciona amb un usuari sense privilegis, sempre va xifrat i no té cap contrasenya escrita al fitxer de configuració.

## 1 · Preparar sso01

```bash
sudo hostnamectl set-hostname sso01.empresa.lab
sudo dnf upgrade -y
sudo cp empresa-ca.crt /etc/pki/ca-trust/source/anchors/ && sudo update-ca-trust
timedatectl                 # «System clock synchronized: yes». Els codis del mòbil depenen de l'hora
```

## 2 · El certificat

La clau es crea aquí i **no surt mai** d'aquí. Al domini només hi va la petició.

```bash
sudo mkdir -p /etc/keycloak && cd /etc/keycloak
sudo openssl req -newkey rsa:3072 -nodes -keyout sso.key -out /tmp/sso.csr \
  -subj "/CN=sso.empresa.lab" -addext "subjectAltName=DNS:sso.empresa.lab"
sudo cp ~/empresa-ca.crt /etc/keycloak/
```

A `dc01`, com a administrador del domini:

```powershell
certreq -submit -config "dc01.empresa.lab\Empresa CA" -attrib "CertificateTemplate:WebServer" sso.csr sso.crt
```

Torna `sso.crt` a `/etc/keycloak/` i comprova'l:

```bash
sudo openssl x509 -in /etc/keycloak/sso.crt -noout -ext subjectAltName -enddate
```

## 3 · Instal·lar

Llegeix el guió abans d'executar-lo. Baixa Keycloak, **compara'n l'empremta**, crea la base de dades i engega el servei:

```bash
--8<-- "exemples/keycloak/installa.sh"
```

```bash
git clone https://github.com/diegogonzalez48/Identitat-Segura.git && cd Identitat-Segura/exemples/keycloak
sudo ./installa.sh
```

## Què hi ha a la configuració

```ini
--8<-- "exemples/keycloak/keycloak.conf"
```

| Decisió | Per què |
| --- | --- |
| `http-enabled=false` | Sense HTTPS no hi ha entrada segura possible |
| `hostname` amb el nom complet | Evita que algú enganyi Keycloak amb un altre nom |
| `cache=local` | Sense això, un sol servidor obre igualment el port 7800 per buscar companys de clúster |
| `http-management-host=127.0.0.1` | Les mètriques diuen massa coses: només des de la mateixa màquina |
| Contrasenyes a `secrets.env` | Només les pot llegir root |

## 4 · El regne i l'administrador de debò

Un **regne** és un món a part: persones, aplicacions i normes. `master` és el que administra els altres, i no s'hi connecta res. Les persones van al regne `empresa`.

```bash
sudo grep ADMIN /etc/keycloak/secrets.env    # la contrasenya de «temporal»
sudo dnf install -y jq
./01-regne.sh
```

Per a què serveix el guió? Un regne acabat de crear ve amb proteccions **apagades**. Això diu l'[auditor](labs/lab2-heretat.md) d'un de nou:

```text
[ALT] No limita els intents de contrasenya
[ALT] El segon factor és voluntari: qui no l'ha activat, entra només amb la contrasenya
[MITJÀ] No guarda qui entra ni qui falla
[MITJÀ] No guarda què canvien els administradors
```

![Protecció contra intents repetits](assets/captures/forca-bruta.png)

**Per acabar**, entra a `https://sso.empresa.lab:8443/admin/` amb `anna.admin`, configura el segon factor, i esborra `temporal`:

```bash
/opt/keycloak/bin/kcadm.sh delete "users/$(/opt/keycloak/bin/kcadm.sh get users -r master -q username=temporal --fields id --format csv --noquotes)" -r master
sudo sed -i '/BOOTSTRAP/d' /etc/keycloak/secrets.env
```

!!! warning "Els guions i el segon factor"
    `kcadm.sh` amb usuari i contrasenya **no sap demanar el codi**. Fes les lliçons L3 a L5 amb `temporal`, i esborra'l en acabar la L5. Més endavant, el que facis per ordres va amb un compte de servei amb els
    permisos justos. La sessió dura poc: si caduca, `kcadm.sh config credentials --server https://sso.empresa.lab:8443 --realm master --user temporal`.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `COMPUTED CHECKSUM did NOT match` | La baixada no és la que toca | **No continuïs.** Torna-la a baixar |
| El servei no engega | Keycloak no pot llegir la clau | `ls -l /etc/keycloak`: grup `keycloak`, permisos 640 |
| La pàgina gira i no carrega | El nom no és el de `hostname` | Entra amb `sso.empresa.lab`, no amb l'adreça |
| `PKIX path building failed` a `kcadm.sh` | El sistema no confia en l'autoritat | `update-ca-trust`, al pas 1 |

??? question "Comprova què has après"
    1. Per què es compara l'empremta si la baixada ja és per HTTPS?
    2. Què passa si algú administra amb `temporal` per sempre?

    ??? success "Solució"
        1. HTTPS assegura amb qui parles, no que el fitxer sigui el que esperaves. L'empremta és al guió i es va revisar un dia concret.
        2. És un compte sense nom: el registre no diu **qui** ha fet el canvi. I la seva contrasenya és en un fitxer.
