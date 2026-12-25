# A2 · Un centre amb Google i Ubuntu

!!! abstract "En 1 minut"
    Si el centre ja té Google Workspace, **no muntis un altre directori**. Ubuntu 26.04 porta **authd**, que deixa entrar a l'ordinador amb el compte de Google.

!!! note "Què s'ha provat"
    Surt de la documentació de Canonical i de Google. No s'ha executat en aquest curs: cal un Workspace.

## Portàtil personal o aula compartida

| | Un portàtil per persona | PC compartits |
| --- | --- | --- |
| Solució | **authd amb Google** | SSSD amb **LDAP segur** de Google |
| Primer cop | Es confirma un codi al mòbil o en un altre equip | Usuari i contrasenya |
| Després | Contrasenya local, també sense internet | La mateixa |
| Segon factor | El de Google, el primer cop | **No en demana** |
| Pega | Es repeteix a cada PC nou | Un certificat a cada PC |

## authd

```bash
sudo apt install authd gnome-shell yaru-theme-gnome-shell
sudo snap install authd-google
sudo mkdir -p /etc/authd/brokers.d
sudo cp /snap/authd-google/current/conf/authd/google.conf /etc/authd/brokers.d/
```

A Google Cloud, un client OAuth de tipus **TVs and Limited Input devices**, i les seves dades a `/var/snap/authd-google/current/broker.conf`:

```ini
[oidc]
issuer = https://accounts.google.com
client_id = EL_TEU_CLIENT
client_secret = EL_TEU_SECRET

[users]
allowed_users = marta@exemple.cat
```

```bash
sudo systemctl restart authd snap.authd-google.authd-google
```

!!! danger "🔒 Seguretat: quatre coses abans de repartir-los"
    1. L'aplicació de Google Cloud, de tipus **Internal**. Si no, podria entrar-hi un compte de Gmail qualsevol.
    2. `allowed_users` amb la persona concreta, no `ALL`.
    3. L'alumnat, **sense `sudo`** a l'equip. Les pràctiques d'administració, en màquines virtuals. Als PC amb LDAP és imprescindible: amb `sudo` es podrien endur el certificat.
    4. Les **claus públiques de SSH se salten authd**. Per a aquests comptes, `PubkeyAuthentication no`.

## La baixa

| Situació | Què passa en suspendre el compte a Google |
| --- | --- |
| L'equip té internet | authd ho consulta i no deixa entrar |
| L'equip **no** en té | La contrasenya local **encara serveix** |

`force_access_check_with_provider = true` tanca aquest forat, però aleshores sense internet no entra ningú. Tria segons si els portàtils van a casa.

## A llarg termini

- Ubuntu 26.04 té suport estàndard fins al 2031, però authd és a `universe`, amb menys garanties. Mira Ubuntu Pro.
- Google no governa els Ubuntu. La configuració, amb [Ansible](https://diegogonzalez48.github.io/Ansible-Segur/).
- Xifratge de disc, actualitzacions automàtiques i un compte local d'emergència a cada equip.

## Sense Google, al laboratori

authd també té un connector genèric d'OpenID Connect (`authd-oidc`), i la documentació l'explica **amb Keycloak**. Pots practicar el mateix amb el teu regne. Compte: demana el **codi de dispositiu**, que és apagat a totes les aplicacions
del curs. Encén-lo només per a un client nou, i pensa en el que has llegit a la [L7](../l07-entra.md#acces-condicional).
