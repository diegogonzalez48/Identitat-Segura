# L6 · Còpies i manteniment

!!! abstract "En 1 minut"
    Si cau Keycloak, no entra ningú enlloc. Cal una còpia que s'hagi **restaurat** alguna vegada, i un pla per a les actualitzacions, perquè només té suport l'última versió.

## La còpia té secrets

Ho vam comprovar mirant la base de dades:

```text
bindCredential | Laboratori-2026-prova
```

És la contrasenya de `svc-keycloak`, **en clar**. També hi ha les claus que signen els tokens. Qui tingui una còpia sense xifrar pot fer-se passar per qualsevol. Per això `copia.sh` la xifra amb la clau pública de qui custodia
les còpies, i el servidor no la pot obrir.

A l'ordinador de qui les custodia:

```bash
gpg --quick-gen-key copies@empresa.lab default default 2y
gpg --armor --export copies@empresa.lab > copies.pub     # només aquest fitxer va a sso01, a /etc/keycloak/
```

A `sso01`:

```bash
sudo ./copia.sh /var/backups/keycloak
```

I porta-la fora: una còpia al mateix servidor no és una còpia.

## Restaurar

```bash
gpg --decrypt keycloak-AAAAMMDD-HHMMSS.tar.gpg | tar -xf - -C restaura/
sudo systemctl stop keycloak
sudo -u postgres psql -c 'DROP DATABASE keycloak' -c 'CREATE DATABASE keycloak OWNER keycloak'
sudo -u postgres pg_restore -d keycloak < restaura/keycloak.dump
sudo systemctl start keycloak
```

!!! tip "Fes-ho de debò"
    Esborra el regne `empresa` del laboratori i recupera'l. Cronometra-ho: aquest número és el que et demanaran el dia que caigui.

Exportar el regne des del web **no és una còpia**: els secrets surten com a `**********`.

## Actualitzar

1. Llegeix la [guia de migració](https://www.keycloak.org/docs/latest/upgrading/) de la versió nova.
2. Fes una còpia i **restaura-la en una màquina de prova**.
3. Canvia `VERSIO` i `SHA256` a `installa.sh` i torna'l a executar. La carpeta antiga es queda a `/opt`.
4. Comprova les dues aplicacions, amb OIDC i amb SAML.

Tornar enrere vol dir **restaurar la còpia**: la versió nova canvia la base de dades quan engega, i l'antiga ja no l'entén.

## Mirar qui entra

![Esdeveniments](assets/captures/esdeveniments.png)

| Esdeveniment | Què pot voler dir |
| --- | --- |
| Molts `LOGIN_ERROR` d'una persona | Ha oblidat la contrasenya, o algú la prova |
| Un `LOGIN_ERROR` de **moltes** persones des d'una adreça | Algú prova una contrasenya comuna amb tothom |
| `USER_DISABLED_BY_TEMPORARY_LOCKOUT` | La protecció ha saltat |
| `UPDATE_CREDENTIAL` que ningú ha demanat | Algú ha afegit un segon factor. Truca a la persona |

També surten a `journalctl -u keycloak`. Si tens el Wazuh de 0378, envia'ls-hi.

## Cada quant

| Quan | Què |
| --- | --- |
| Cada nit | Còpia xifrada, fora del servidor |
| Cada mes | Actualitzar AlmaLinux i mirar si hi ha un Keycloak nou |
| Cada trimestre | [Auditor](labs/lab2-heretat.md), i repassar qui és a `g-sso-admins` i a *Domain Admins* |
| Cada any | Restaurar una còpia, renovar certificats i canviar la contrasenya de `svc-keycloak` |
