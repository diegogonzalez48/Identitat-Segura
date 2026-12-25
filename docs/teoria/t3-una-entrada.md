# T3 · Una sola entrada

!!! abstract "En 1 minut"
    Amb l'entrada única (SSO) demostres qui ets **un cop**, davant d'un servei que en sap, i les aplicacions se'n refien. Cap d'elles veu la teva contrasenya. S'hi guanya comoditat i seguretat alhora, cosa poc
    habitual, a canvi de dependre molt d'un sol servei.

## Un exemple de cada dia: la polsera del festival

A l'entrada d'un festival fas cua, ensenyes l'entrada i el DNI, i et posen una **polsera**. A partir d'aquí, a cada escenari i a cada barra només miren la polsera. Ningú torna a demanar-te el DNI.

| Al festival | En informàtica |
| --- | --- |
| La taquilla | **Proveïdor d'identitat** (IdP): Keycloak, Entra ID, Google |
| Els escenaris i les barres | **Aplicacions**: correu, intranet, tiquets |
| La polsera | **Token**: un paper digital que diu qui ets |
| El color de la polsera (general, VIP) | **Claims** o atributs: grups, correu, rol |
| Que no es pugui arrencar i passar a un altre | La **signatura** i la caducitat |
| «Només vàlida dissabte» | Data de **caducitat** |

Fixa't en una cosa: el cambrer no sap com et dius ni ha vist el teu DNI. Es refia de la taquilla. Si la taquilla regala polseres a qualsevol, **tot el festival té un problema**. D'aquesta relació se'n diu **confiança**,
i és el que es configura quan es connecta una aplicació.

## Què passa quan prems «Entra»

1. La Marta obre la intranet. La intranet no la coneix.
2. En comptes de demanar-li la contrasenya, l'**envia** al proveïdor d'identitat. L'adreça del navegador canvia.
3. Allà la Marta escriu la contrasenya i el segon factor. **Només allà.**
4. El proveïdor la torna a la intranet amb una prova signada.
5. La intranet comprova la signatura, mira els grups i la deixa passar.
6. Més tard obre els tiquets. També l'envien al proveïdor, però ell **ja la coneix**: la torna a l'instant. Ella no veu res.

El punt 3 té una conseqüència molt pràctica. Es pot ensenyar a tota l'empresa una sola norma: **«la contrasenya només s'escriu en aquesta adreça»**. Qualsevol altra pàgina que la demani és sospitosa, encara que porti el nostre logotip.

Si has premut alguna vegada «Continua amb Google» en una botiga, ja ho has fet servir. La botiga no sap la teva contrasenya de Google: Google li ha dit que ets tu.

## Què hi guanyes i què hi arrisques

| Guanyes | Arrisques | Com es compensa |
| --- | --- | --- |
| Una contrasenya en lloc de deu | Una contrasenya robada ho obre tot | Segon factor, sempre |
| Un sol lloc on aplicar normes | Un error allà afecta tothom | Provar els canvis i revisar-los entre dos |
| Un sol registre de qui entra | Si cau, no entra ningú | Còpies, un segon servidor i comptes d'emergència |
| Les aplicacions no guarden contrasenyes | El proveïdor sap on entra cadascú i quan | Guardar només el que cal, i dir-ho a la gent |
| Tancar en un lloc | Es **pensa** que tot es tanca sol | Ho veurem més avall |

## Els idiomes: LDAP, Kerberos, SAML, OAuth i OpenID Connect

N'hi ha uns quants perquè han nascut en èpoques i llocs diferents. Per orientar-se n'hi ha prou amb això:

| Idioma | Nascut per a | Comparació | On viu avui |
| --- | --- | --- | --- |
| **LDAP** | Consultar un directori | Trucar a recepció i preguntar | Dins de l'empresa |
| **Kerberos** | Entrar a serveis d'una xarxa | Un talonari de tiquets per a tot el dia | Dominis de Windows |
| **SAML** | Webs d'empresa | Una carta segellada, molt formal | Administració i gran empresa |
| **OAuth 2.0** | Donar permís a una aplicació | La clau de l'aparcacotxes: engega el cotxe, no obre el maleter | Aplicacions i API |
| **OpenID Connect** | Dir qui ets, sobre OAuth | L'anterior, amb el teu DNI enganxat | Gairebé tot el que és nou |

La confusió més habitual és entre els dos últims. **OAuth** respon «aquesta aplicació pot llegir el meu calendari?». **OpenID Connect** respon «qui és aquesta persona?». Fer servir OAuth sol per saber qui és algú és un error conegut.

Un detall que explica molts problemes: amb **LDAP**, l'aplicació et demana la contrasenya **a tu** i la prova al directori. Per tant, la veu. És centralitzat, però no és entrada única: l'has d'escriure a cada lloc, i cada aplicació la podria
perdre.

??? info "Per anar més enllà: un token per dins"
    Un token d'OpenID Connect és un **JWT**: tres trossos separats per punts, en base64url. Aquest està generat per a aquesta pàgina:

    ```text
    eyJhbGciOiJSUzI1NiIsImtpZCI6ImNsYXUtMSJ9      ← capçalera
    .eyJpc3MiOiJodHRwczovL3Nzby5lbXByZXNhLmxh…   ← contingut
    .260idgnYf2_DCOO5ZbEkEFk1yVzB…      ← signatura
    ```

    Els dos primers es poden llegir sense cap clau:

    ```json
    {"alg": "RS256", "kid": "clau-1"}
    {
      "iss": "https://sso.empresa.lab:8443/realms/empresa",
      "sub": "3a5e8fdb",
      "aud": "intranet",
      "preferred_username": "marta.puig",
      "groups": ["g-intranet", "g-tiquets"],
      "iat": 1798236000,
      "exp": 1798236300
    }
    ```

    **No va xifrat: va signat.** Qualsevol el pot llegir, i per això no s'hi posen secrets. El que no es pot fer és canviar-lo. Vam afegir `g-direccio` als grups i comprovar la signatura:

    ```text
    original   -> valid
    modificat  -> InvalidSignature
    ```

    Qui el rep ha de comprovar **sis** coses, i no només la signatura: signatura amb la clau publicada del proveïdor, algorisme esperat, `iss`, `aud`, `exp` i `nonce`. Si es deixa `aud`, un token fet per a la botiga serviria per a les nòmines.

??? info "Per anar més enllà: el flux amb codi i PKCE"
    El recomanat avui, també per a mòbils i webs d'una sola pàgina, és **Authorization Code amb PKCE**:

    1. L'aplicació inventa un secret temporal i n'envia el *hash* (`code_challenge`).
    2. El navegador torna amb un **codi** d'un sol ús, que dura segons.
    3. L'aplicació bescanvia el codi **de servidor a servidor**, i ensenya el secret original (`code_verifier`).

    Un codi interceptat no serveix sense el secret. I el token no passa mai per l'adreça del navegador.

    | Peça | Vida habitual | Per a què |
    | --- | --- | --- |
    | Codi | Segons | Bescanviar-lo un cop |
    | *ID token* | Minuts | Dir a l'aplicació qui ets. **No** és per cridar una API |
    | *Access token* | 5 a 60 minuts | Cridar una API |
    | *Refresh token* | Hores o dies | Demanar-ne un altre sense molestar. És el més delicat |

    Dos fluxos vells que encara es veuen i s'han d'evitar: l'**implícit** (el token viatja per l'adreça) i el de **contrasenya** (l'aplicació la veu, i se salta el segon factor). L'RFC 9700 recull les bones pràctiques.

??? info "Per anar més enllà: Kerberos en quatre passos"
    1. En iniciar la sessió, demostres la contrasenya al controlador de domini i et dona un **TGT**, el talonari. Dura unes 10 hores.
    2. Vols obrir una carpeta: ensenyes el TGT i demanes un **tiquet de servei** per a aquell servidor.
    3. Ensenyes el tiquet al servidor.
    4. El servidor el comprova **sense preguntar a ningú**, amb una clau que comparteix amb el domini.

    La contrasenya no viatja mai. El rellotge és crític: amb més de cinc minuts de diferència, falla. El tiquet porta els grups a dins, i per això un canvi de grup **no es nota fins que tornes a iniciar la sessió**. I el compte `krbtgt`, que signa tots els
    talonaris, és el secret més valuós d'un domini.

??? info "Per anar més enllà: SAML comparat amb OpenID Connect"
    | | SAML 2.0 | OpenID Connect |
    | --- | --- | --- |
    | Any | 2005 | 2014 |
    | Format | XML signat (*assertion*) | JSON signat (JWT) |
    | Com viatja | Pel navegador, en un formulari | Codi pel navegador, token de servidor a servidor |
    | Mòbils i API | Malament | Bé |
    | Configuració | Intercanvi de metadades i certificats | Adreça de descoberta i un secret |
    | On falla més | Signatures XML mal comprovades, certificats caducats | Adreces de retorn massa obertes |

    SAML no desapareixerà aviat: hi ha moltes aplicacions que només parlen això. Però per a una de nova, el sector tria OpenID Connect. Un senyal: AlmaLinux 10 porta el mòdul d'Apache per a OpenID Connect, i el de SAML ha quedat en un
    repositori de la comunitat.

## Sessions: per què sortir no és sortir

Quan entres, l'aplicació et dona una **galeta**, un numeret que el navegador ensenya a cada clic perquè no hagis de tornar a entrar. Si tens tres aplicacions obertes, tens **quatre** sessions: una a cada aplicació i una al proveïdor.

Tornem al festival. Si a la taquilla t'anul·len l'entrada, la polsera **continua al canell**. Els cambrers no ho saben. Cal que algú els avisi, o que la polsera caduqui.

És exactament el que vam mesurar en aquest curs: en desactivar el compte de la Marta, ja no podia entrar **de nou**, però continuava dins del que tenia obert. Hi ha tres maneres d'arreglar-ho, i es combinen:

| Manera | Al festival | Pega |
| --- | --- | --- |
| Sessions curtes | Polseres que valen una hora | Més anades a la taquilla |
| Avisar cada aplicació | La taquilla truca a les barres | No totes agafen el telèfon |
| Preguntar cada vegada | Cada barra truca a la taquilla | Més lent, i si la taquilla cau, ningú beu |

El [lab 1](../labs/lab1-baixa.md) ho fa amb màquines de debò.

??? info "Per anar més enllà: tancament i avaluació contínua"
    - **Back-channel logout** (OpenID Connect): el proveïdor avisa l'aplicació directament, de servidor a servidor. Funciona encara que la persona no hi col·labori.
    - **Front-channel** i el *Single Logout* de SAML més habitual: passen pel navegador. Si la persona tanca la tapa, no passa res.
    - **Introspecció** de tokens (RFC 7662): preguntar si encara val. Precisa, però afegeix una consulta a cada petició.
    - **Avaluació contínua**: Microsoft en diu CAE, i l'estàndard obert és **CAEP**, dins del *Shared Signals Framework*. El proveïdor envia esdeveniments («aquesta sessió s'ha revocat») a qui hi estigui subscrit.
    - **Tokens lligats al client** (DPoP o mTLS): un token copiat no serveix en una altra màquina. Resol un problema que el segon factor no toca: que algú s'endugui la sessió **ja oberta**.

## Federació: refiar-se de la taquilla d'un altre

De vegades el proveïdor és d'**una altra organització**. Una investigadora de la UPC entra a una revista científica amb el compte de la universitat; la revista no li ha creat cap compte. Això és **federació**. El mateix passa quan entres a un tràmit amb
l'idCAT Mòbil: l'ajuntament es refia de qui t'ha identificat.

El que s'accepta en federar és important: **si la seva seguretat falla, la teva també**. Per això es limita què pot fer qui ve de fora i es revisa sovint.

??? question "Preguntes de repàs"
    1. Al festival, què seria robar una polsera? I què hi pot fer la caducitat?
    2. Una aplicació demana usuari i contrasenya a la seva pròpia pantalla i els comprova amb LDAP. És entrada única? Què veu l'aplicació?
    3. Un company diu: «el token va en base64, està xifrat». Què li respons?
    4. Per què no n'hi ha prou amb un segon factor si algú s'endú la galeta d'una sessió oberta?
    5. *(Més difícil)* Què podria passar si la intranet accepta tokens sense mirar per a qui estan fets?

    ??? success "Respostes"
        1. Fer servir la sessió d'un altre. La caducitat no ho evita, però redueix el temps en què serveix.
        2. No. És una sola llista, però s'ha d'escriure a cada lloc, i l'aplicació **veu la contrasenya**.
        3. Que base64 és una manera d'escriure, no de protegir. Qualsevol el llegeix. El que té és una signatura, que impedeix canviar-lo.
        4. El segon factor es demana en entrar. Qui té la galeta ja és a dins. Hi ajuden les sessions curtes, els tokens lligats a l'equip i un ordinador net.
        5. Que un token legítim, fet per a una altra aplicació amb menys control, servís per entrar a la intranet.
