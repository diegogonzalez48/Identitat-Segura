# L9 · Comparar i triar

!!! abstract "En 1 minut"
    No hi ha un guanyador. Hi ha el que ja tens, qui ho mantindrà i on poden ser les dades. El que dura són els **protocols**: qui entén OIDC i SAML es mou entre marques.

Dades de desembre de 2026. Els preus i les edicions canvien.

## Els tres del curs

| | Entra ID | Google | AD + Keycloak |
| --- | --- | --- | --- |
| Directori | Sí | Sí | Active Directory |
| Entrada única | Sí | Sí | Sí |
| Segon factor i passkeys | Sí | Sí | Sí |
| Accés condicional | Amb P1 | Edicions superiors | A mà, amb fluxos |
| Detectar risc amb dades de tot el món | Amb P2 | En part | **No** |
| Alta i baixa automàtica (SCIM) | Sí | Sí, amb un catàleg | Recent: suport oficial des de la 26.8 |
| Governar equips | Intune, a part | Inclòs en part | GPO, només Windows |
| Funciona sense internet | No | No | **Sí** |
| On són les dades | Microsoft | Google | **A casa** |
| Qui l'actualitza i fa còpies | Microsoft | Google | **Tu** |

El programari lliure no surt gratis: **canvia una factura per hores teves**. I qui no té aquestes hores acaba amb un Keycloak de fa tres anys obert a internet.

## Altres de comercials

| Producte | Per a què destaca | Compte amb |
| --- | --- | --- |
| **Okta** | No depèn de cap núvol i té molts connectors | Preu per persona i mes |
| **Ping Identity** | Gran empresa, entorns barrejats | Complex |
| **AWS IAM Identity Center** | Entrar a molts comptes d'AWS. El servei no es cobra | No és un directori d'empresa complet |
| **JumpCloud** | Pime amb Windows, Mac i Linux | Comprova si encara hi ha pla gratuït: les fonts no coincideixen |
| **CyberArk** | Comptes amb privilegis | És una peça, no el tot |
| **IBM Verify, One Identity, Thales** | Gran empresa i sectors regulats | Projectes llargs |

## Altres de lliures

| Projecte | Per a què destaca | Compte amb |
| --- | --- | --- |
| **FreeIPA** | Governar servidors Linux: `sudo`, Kerberos | [Els Windows no s'hi uneixen](ampliacio/a1-freeipa.md) |
| **Samba AD** | Un domini de Windows sense Windows Server | No ve amb AlmaLinux ni serveix de base per a l'híbrid de Microsoft |
| **authentik** | Fàcil de començar, amb portal | Algunes funcions són de pagament |
| **Zitadel** | Moltes organitzacions alhora | Llicència AGPL des de la versió 3 |
| **Kanidm** | Petit, modern i amb passkeys | Comunitat petita |
| **Authelia** | Posar una porta davant de webs pròpies | No és un directori |

## I les estadístiques?

**No n'hi ha cap de fiable** sobre quantes empreses fan servir cada producte. El que hi ha són estimacions d'ingressos de consultores privades, i no coincideixen: una dona a Microsoft un 16 % del mercat i a
Okta un 11 %; una altra, entre 15 i 20 % i entre 12 i 21 %. Mesuren **diners, no ús**: Entra ID va inclòs a Microsoft 365, i Keycloak no surt perquè no es ven.

A Catalunya hi ha un cas públic. La Generalitat, segons la seva documentació, té un sistema d'identitat propi (**GICAR**) que sincronitza diversos Active Directory amb **Entra ID**, i que també fa servir **Keycloak** per
a aplicacions web. Són les mateixes peces d'aquest curs.

## Cinc preguntes abans de triar

1. **Què tenim ja?** Si es paga Microsoft 365, Entra ID ja hi és.
2. **Qui ho mantindrà** a l'agost, i quan aquesta persona marxi?
3. **On poden ser les dades?** Menors, salut i administració tenen normes.
4. **Què passa si cau?** Internet, el proveïdor o el nostre servidor.
5. **Com en sortim?** Amb OIDC i SAML es canvia de proveïdor. Amb connectors propis, no.

Ara, al [lab 3](labs/lab3-tria.md).
