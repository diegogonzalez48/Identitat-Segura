# A1 · FreeIPA per als Linux

!!! abstract "En 1 minut"
    FreeIPA fa per als Linux el que Active Directory fa per als Windows: qui entra a cada màquina i qui hi pot fer `sudo`, des d'un sol lloc. És lliure i ve amb AlmaLinux 10.

!!! note "Què s'ha provat"
    Aquesta ampliació surt de la documentació de Red Hat i de FreeIPA. No s'ha executat en aquest curs.

## Quan val la pena

Quan tens molts servidors Linux. Per a dos o tres, Ansible és més senzill. Per a webs, no cal: ja tens Keycloak.

| Màquina | Memòria | Adreça |
| --- | --- | --- |
| `ipa01.linux.empresa.lab`, AlmaLinux 10 | 2 GB o més | 10.10.10.40 |
| `alma01.linux.empresa.lab`, AlmaLinux 10 | 1 GB | 10.10.10.41 |

El domini és `linux.empresa.lab`, **no** `empresa.lab`: dos amos per al mateix nom de DNS i de Kerberos es trepitgen.

## Servidor i client

```bash
# ipa01
sudo dnf install -y ipa-server ipa-server-dns
sudo ipa-server-install --realm LINUX.EMPRESA.LAB --domain linux.empresa.lab --setup-dns --forwarder 10.10.10.10 --mkhomedir
```

```bash
# alma01, amb ipa01 com a DNS
sudo dnf install -y ipa-client
sudo ipa-client-install --mkhomedir
```

## Qui entra i qui fa sudo

```bash
kinit admin
ipa group-add administradors-web
ipa user-add marta --first=Marta --last=Puig --password
ipa group-add-member administradors-web --users=marta

# Qui pot entrar i a on
ipa hbacrule-add web-ssh
ipa hbacrule-add-user web-ssh --groups=administradors-web
ipa hbacrule-add-host web-ssh --hosts=alma01.linux.empresa.lab
ipa hbacrule-add-service web-ssh --hbacsvcs=sshd --hbacsvcs=sudo
ipa hbactest --user=marta --host=alma01.linux.empresa.lab --service=sshd

# Què pot fer com a root
ipa sudocmd-add '/usr/bin/systemctl restart httpd'
ipa sudorule-add reinicia-web
ipa sudorule-add-user reinicia-web --groups=administradors-web
ipa sudorule-add-host reinicia-web --hosts=alma01.linux.empresa.lab
ipa sudorule-add-allow-command reinicia-web --sudocmds='/usr/bin/systemctl restart httpd'
```

!!! danger "🔒 Seguretat: la regla `allow_all`"
    FreeIPA ve amb una regla que deixa entrar **tothom a tot arreu**. Quan les teves funcionin, i ho hagis comprovat amb `hbactest`: `ipa hbacrule-disable allow_all`. Abans no, o et quedaràs fora.

Una regla nova de `sudo` **triga** a arribar: SSSD la guarda una estona. No és un error.

## Per què un Windows no s'hi uneix

Un Windows no busca només Kerberos i LDAP: busca un controlador de domini d'Active Directory, amb els seus serveis i les seves GPO. FreeIPA no ho és, i el projecte diu clarament que **no té previst** governar Windows. Hi
ha receptes amb `ksetup`: fan entrar amb la contrasenya i prou, i sense suport.

| Vull… | Solució |
| --- | --- |
| Windows en un domini | Active Directory |
| Que les persones d'AD entrin als Linux | Una **confiança** entre FreeIPA i AD |
| Windows sense domini | Compte local, i Keycloak per a les webs |

## La confiança amb Active Directory

Red Hat l'admet a la versió 10 amb Windows Server 2025. Les persones continuen a AD, i FreeIPA només governa les màquines:

```bash
sudo dnf install -y ipa-server-trust-ad
sudo ipa-adtrust-install
ipa dnsforwardzone-add empresa.lab --forwarder=10.10.10.10 --forward-policy=only
ipa trust-add --type=ad empresa.lab --admin administrator --password
```

A `dc01` cal un reenviador condicional de `linux.empresa.lab` cap a `10.10.10.40`. Les persones creades **només** a FreeIPA no arriben mai a Entra ID: la sincronització de Microsoft llegeix Active Directory.

!!! warning "DNSSEC"
    Red Hat avisa que a la versió 10 no funciona bé dins de FreeIPA. No l'activis en aquest laboratori.
