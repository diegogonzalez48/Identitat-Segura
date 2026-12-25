# L0 · Identitat i laboratori

!!! abstract "En 1 minut"
    **Autenticar** és saber qui ets. **Autoritzar** és decidir què pots fer. Un servei d'identitat fa bé el primer; el segon, si no el configures tu, no el fa ningú.

## Les quatre peces

| Peça | Pregunta que respon | Al laboratori | A Microsoft | A Google |
| --- | --- | --- | --- | --- |
| **Directori** | Qui hi ha i de quins grups és? | Active Directory | Active Directory i Entra ID | Cloud Directory |
| **Proveïdor d'identitat** (IdP) | Qui és aquesta persona que vol entrar? | Keycloak | Entra ID | Google |
| **Aplicació** (client) | Què li deixo fer? | Intranet i tiquets | Microsoft 365 i la resta | Gmail, Drive i la resta |
| **Dispositiu** | És un equip de confiança? | No ho mirem | Intune | Gestió de dispositius |

## Els protocols

| Protocol | Per a què | On el trobaràs |
| --- | --- | --- |
| **LDAP** | Consultar el directori | Aplicacions antigues, tallafocs, Keycloak |
| **Kerberos** | Entrar un cop i obrir carpetes i impressores | Dins del domini |
| **OpenID Connect** (OIDC) | Entrar a webs i mòbils. Va sobre OAuth 2.0 | Aplicacions noves |
| **SAML** | El mateix, amb XML signat | Empresa i administració |
| **SCIM** | Crear i esborrar comptes a les aplicacions, sol | Serveis al núvol |

LDAP i Kerberos es queden a la xarxa de casa. OIDC i SAML estan fets per a internet: l'aplicació **no veu mai la contrasenya**.

## Una entrada, pas a pas

```text
 Navegador               Intranet                Keycloak              Active Directory
     │  1. vull entrar       │                       │                        │
     │──────────────────────▶│                       │                        │
     │  2. ves a Keycloak    │                       │                        │
     │◀──────────────────────│                       │                        │
     │  3. usuari, contrasenya i codi                │  4. és bona? (LDAPS)   │
     │──────────────────────────────────────────────▶│───────────────────────▶│
     │  5. torna amb un codi d'un sol ús             │◀───────────────────────│
     │◀──────────────────────────────────────────────│                        │
     │  6. aquí el tens      │  7. el bescanvia      │                        │
     │──────────────────────▶│──────────────────────▶│                        │
     │  8. dins              │  qui és i quins grups │                        │
     │◀──────────────────────│◀──────────────────────│                        │
```

Compta les **sessions**: n'hi ha una a Keycloak i una altra a **cada** aplicació. Quan algú se'n va, s'han de tancar totes. Recorda-ho.

## El laboratori

```text
   dc01 · Windows Server 2025            sso01 · AlmaLinux 10             web01 · AlmaLinux 10
   domini, DNS i certificats  ◀──LDAPS── Keycloak i PostgreSQL ◀──HTTPS── intranet (OIDC)
   10.10.10.10                           10.10.10.30                      tiquets  (SAML)
                                                                          10.10.10.31
```

| Persona | Grups | Ha d'entrar a |
| --- | --- | --- |
| `marta.puig` | `g-intranet`, `g-tiquets` | Tot |
| `anna.soler` | `g-intranet`, `g-sso-admins` | La intranet |
| `pere.vidal` | `g-intranet` | La intranet |
| `joan.roca` | Cap | Enlloc, encara que la contrasenya sigui bona |

En Joan és el més important. Si entra, has autenticat però no has autoritzat.

!!! danger "🔒 Seguretat: noms inventats"
    No facis servir persones reals ni les teves contrasenyes, ni connectis el laboratori al domini del centre.

??? question "Comprova què has après"
    1. En Joan escriu bé la contrasenya i la intranet li diu que no. És un error?
    2. Per què és millor que l'aplicació no vegi la contrasenya?
    3. Quantes sessions té oberta la Marta si és a la intranet i als tiquets?

    ??? success "Solució"
        1. No. S'ha identificat, però no té permís.
        2. Si l'aplicació té un forat, la contrasenya no s'escapa, i el segon factor es configura en un sol lloc.
        3. Tres: Keycloak, intranet i tiquets.
