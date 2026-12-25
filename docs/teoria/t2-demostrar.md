# T2 · Demostrar qui ets

!!! abstract "En 1 minut"
    Pots demostrar qui ets amb una cosa que **saps**, que **tens** o que **ets**. Una de sola és fràgil; dues de diferents ho compliquen molt a qui vol fer-se passar per tu. Les **passkeys** són el pas següent: no hi ha
    res per recordar, i res que algú et pugui fer dir.

## Un exemple de cada dia: el caixer

Per treure diners necessites la **targeta** i el **PIN**. Si et roben la targeta, no saben el PIN. Si et miren el PIN per sobre l'espatlla, no tenen la targeta. Cap de les dues coses serveix sola.

Fa dècades que tothom ho troba normal al caixer. A l'ordinador, en canvi, durant anys n'hi va haver prou amb el PIN.

## Les tres menes de prova

| Factor | Exemples | Punt feble |
| --- | --- | --- |
| Una cosa que **saps** | Contrasenya, PIN, frase | Es pot endevinar, reaprofitar o fer dir |
| Una cosa que **tens** | Mòbil, targeta, clau USB | Es pot perdre o robar |
| Una cosa que **ets** | Empremta, cara | No es pot canviar si es filtra |

**Dos factors** vol dir dos de **menes diferents**. Una contrasenya i una pregunta secreta són dues coses que saps: és un factor repetit, no dos. Qui t'enganya per aconseguir l'una, aconsegueix l'altra.

## La contrasenya

### Per què falla

Una contrasenya té un problema de fons: **per fer-la servir, l'has d'ensenyar**. Cada vegada que l'escrius, li dones a algú. Si aquell algú no és qui et penses, ja la té. Les maneres en què se solen perdre són
sempre les mateixes:

- **Reaprofitar-la.** Fas servir la mateixa al correu i a una botiga petita. Roben la botiga. Ara tenen el teu correu. No t'ha fallat el correu: t'ha fallat la botiga.
- **Que sigui previsible.** `Barcelona2026` té majúscula, minúscules i números, i surt a totes les llistes.
- **Escriure-la en una pàgina falsa** que s'assembla a la bona.
- **Compartir-la** perquè la companya pugui mirar una cosa mentre ets de vacances.

### Què la fa bona

La recomanació ha canviat, i molts consells que encara se senten són antics. La norma de referència és la del NIST, l'institut d'estàndards dels Estats Units, en la revisió 4:

| Consell antic | El que es recomana ara | Per què |
| --- | --- | --- |
| Vuit caràcters amb símbols | **15 o més** si és l'única prova. Sense obligar a posar símbols | La llargada pesa més. Els símbols obligatoris donen `Barcelona2026!` |
| Canviar-la cada 90 dies | Només si hi ha **sospita** que s'ha filtrat | La gent canvia un número del final |
| No la deixis enganxar | **Deixar enganxar** i omplir sola | Així es poden fer servir gestors de contrasenyes |
| Preguntes secretes | **Prohibides** | El nom del gos és a les xarxes |
| — | Comparar-la amb **llistes de contrasenyes filtrades** | És el control que més serveix |

A la pràctica, per a una persona: un **gestor de contrasenyes** que en faci una de diferent per a cada lloc, i una sola frase llarga per obrir-lo. Quatre o cinc paraules que no tinguin res a veure entre elles són fàcils de
recordar i llargues.

??? info "Per anar més enllà: com s'ha de desar una contrasenya"
    Un servidor ben fet **no sap** la teva contrasenya. Desa el resultat d'una funció que només va en un sentit, un *hash*. Quan entres, la torna a calcular i compara.

    El problema: amb una funció normal, dues persones amb la mateixa contrasenya tenen el mateix resultat. Execució real amb `Barcelona2026`:

    ```text
    SHA-256  Marta  edc8e268f0c58084e1ae56dc764492c0…
    SHA-256  Pere   edc8e268f0c58084e1ae56dc764492c0…      ← idèntics: es veu que és la mateixa
    ```

    La solució té dues parts. La **sal**, un valor a l'atzar diferent per a cadascú, i una funció **lenta a propòsit** (Argon2id, scrypt, bcrypt):

    ```text
    scrypt   Marta  sal c15c81924cee6607   caca5f850c05cb307d5b274f9ba8f42e
    scrypt   Pere   sal 2a722f72fb0af279   a0219ca5815c2360f16ac0f1ded82f90
    ```

    La lentitud és el que protegeix. En una màquina petita vam mesurar uns **2,4 milions** de SHA-256 per segon i uns **15** scrypt per segon. Tu no notes una espera de 70 mil·lisegons; qui en vol provar milions, sí.

    Kerberos és un cas a part: el controlador de domini desa claus derivades de la contrasenya que **serveixen per entrar**, sense haver-la d'esbrinar. Per això la còpia d'un controlador de domini és tan delicada com el mateix domini.

??? info "Per anar més enllà: entropia i límit d'intents"
    L'entropia mesura quantes possibilitats hi ha, en bits: *llargada × log₂(símbols possibles)*. Només val si es tria **a l'atzar**.

    | Contrasenya a l'atzar | Càlcul | Bits |
    | --- | --- | --- |
    | 8 caràcters entre 94 símbols | 8 × 6,55 | 52 |
    | 15 lletres minúscules | 15 × 4,70 | 71 |
    | 5 paraules d'una llista de 7.776 | 5 × 12,92 | 65 |

    Cada bit més és el **doble** de feina. Contra un servidor que limita els intents, 40 bits ja són moltíssims. Contra una base de dades robada, on ningú limita res, no. Per això calen les dues defenses: limitar intents i desar-les bé.

## El segon factor

El segon factor (MFA, 2FA o *verificació en dos passos*) atura l'atac més comú de tots: que algú ja tingui la teva contrasenya. Però no tots protegeixen igual. La pregunta que els separa és: **me'l poden fer dir?**

| Segon factor | Com funciona | Me'l poden fer dir? |
| --- | --- | --- |
| SMS | T'envien un codi | **Sí**. I es pot desviar el número. Només si no hi ha res més |
| Codi a l'aplicació | El mòbil en calcula un cada 30 segons | **Sí**, si l'escrius en una web falsa |
| Avís al mòbil | Prems «Accepta» | No el dius, però pots acceptar-ne un que **no has demanat** |
| Avís amb número | Escrius al mòbil el número que surt a la pantalla | Més difícil |
| **Clau física o passkey** | El dispositiu respon per tu | **No**: no hi ha res per dir |

!!! warning "Si arriba un avís que no has demanat"
    Vol dir que algú **ja té la teva contrasenya**. No l'acceptis, encara que n'arribin deu de seguits per cansar-te, i avisa. Rebutjar-lo i callar és deixar la feina a mitges.

??? info "Per anar més enllà: d'on surt el codi de sis xifres"
    El mòbil i el servidor comparteixen un secret (el del codi QR) i l'hora. Tots dos calculen el mateix, sense parlar-se:

    ```text
    interval = segons des de l'1/1/1970, dividit entre 30
    codi     = HMAC-SHA1(secret, interval) → 31 bits → 6 últimes xifres
    ```

    És TOTP (RFC 6238). D'aquí en surten tres conseqüències. Funciona **sense cobertura**. Si el rellotge va malament, **falla**. I el servidor ha de desar el secret de manera que el pugui llegir: si li roben la base de dades, també roben
    els segons factors. Una passkey no té aquest problema, perquè el servidor només té la clau pública.

## Les passkeys

Una passkey és una clau que crea el teu dispositiu per a **una web concreta**. Per fer-la servir desbloqueges el mòbil o l'ordinador com sempre, amb l'empremta, la cara o el PIN.

La diferència amb tot l'anterior és profunda. Amb una contrasenya, demostres que saps un secret **ensenyant-lo**. Amb una passkey, demostres que el tens **sense ensenyar-lo**. És com signar un paper: qui coneix la teva
signatura pot comprovar que és bona, però no la pot fer.

| | Contrasenya i codi | Passkey |
| --- | --- | --- |
| Què s'ha de recordar | Una frase per a cada lloc | Res |
| Què guarda el servidor | Una cosa que val la pena robar | Una clau pública, que no serveix per entrar |
| En una pàgina falsa | L'escrius sense adonar-te'n | **No surt**: és d'un altre domini |
| Es pot repetir a dos llocs | Sí, i tothom ho fa | Impossible |

**I l'empremta, on va?** Enlloc. Es queda al dispositiu i només serveix per desbloquejar la clau. La web no la veu mai. És una de les preguntes que més es fan, i la resposta tranquil·litza.

**I si perdo el mòbil?** És la pregunta bona, i té dues respostes. La majoria se sincronitzen amb el compte de Google, Apple, Microsoft o amb el gestor de contrasenyes, i tornen soles al mòbil nou. Per a comptes delicats se'n fan servir que no
surten del dispositiu, i aleshores cal tenir-ne **dues** des del primer dia.

??? info "Per anar més enllà: WebAuthn pas a pas"
    Les passkeys són FIDO2: **WebAuthn** entre la web i el navegador, i **CTAP** entre el navegador i la clau.

    1. En registrar-la, el dispositiu crea un parell de claus. La pública va al servidor; la privada es queda.
    2. En entrar, el servidor envia un **repte** a l'atzar, d'un sol ús.
    3. El navegador hi afegeix **l'origen real** de la pàgina. No ho decideix la persona, ni la pàgina.
    4. El dispositiu comprova que ets tu i ho signa tot.
    5. El servidor comprova signatura, repte i origen.

    El pas 3 és el que la fa resistent a les pàgines falses: la signatura feta per a un altre origen no val.

    | | Sincronitzada | Lligada al dispositiu |
    | --- | --- | --- |
    | Exemple | iCloud, Google, gestor | Clau USB, Windows Hello |
    | Si perds l'aparell | Es recupera | Es perd |
    | Nivell NIST màxim | AAL2 | AAL3, si la clau no es pot exportar |
    | Punt feble | El compte que la sincronitza | Tenir-ne només una |

    Els **AAL** són els nivells de garantia del NIST. A l'AAL2 s'ha d'oferir almenys una opció resistent a la pesca; a l'AAL3 és obligatòria.

## Biometria: còmoda, però no màgica

Una empremta no és un secret: la deixes a cada got. I si es filtra, no te'n pots posar una altra. Per això ha de servir **només per desbloquejar un aparell que tens**, mai com a única prova enviada a un servidor. El NIST hi està
d'acord: només dins d'un doble factor, i sempre amb una alternativa per a qui no vulgui o no pugui.

També hi ha llei: quan serveixen per identificar persones, les dades biomètriques són de **categoria especial** al RGPD. Un sistema que envia les empremtes de la plantilla a un servidor necessita molt més que el vistiplau d'informàtica. L'empremta que no surt
del teu mòbil és un altre cas.

## La porta del darrere: recuperar el compte

Pots tenir la millor clau del món, i que algú truqui a informàtica dient «soc la Marta, he perdut el mòbil i tinc una reunió d'aquí a cinc minuts». **La seguretat d'un compte és la de la seva manera més fàcil de recuperar-lo.**

Un bon procés té quatre coses: no depèn de la pressa de qui truca, comprova la identitat **per un canal que ja es coneixia**, queda apuntat, i la persona rep un avís als contactes antics.

??? question "Preguntes de repàs"
    1. Un web demana contrasenya i, després, el nom de la teva primera escola. Són dos factors?
    2. La política de l'empresa obliga a canviar la contrasenya cada dos mesos. Què diries a qui la va escriure?
    3. Explica a algú que no és d'informàtica per què una passkey no es pot robar amb una pàgina falsa.
    4. En Pere rep tres avisos seguits al mòbil a les onze de la nit. Què ha passat i què ha de fer?
    5. *(Més difícil)* A una empresa li roben la base de dades d'usuaris. Què poden fer amb els *hash* scrypt, amb els secrets TOTP i amb les claus públiques de les passkeys?

    ??? success "Respostes"
        1. No. Són dues coses que saps. A més, l'escola es pot trobar.
        2. Que les recomanacions actuals ho desaconsellen: porta a contrasenyes previsibles. És millor llargada, comparar amb llistes filtrades i segon factor, i canviar-la només si hi ha sospita.
        3. El teu aparell només treu la clau a la web on es va crear. A la falsa no en troba cap, encara que tu et pensis que és la bona.
        4. Algú té la seva contrasenya i prova d'entrar. Rebutjar-los, canviar la contrasenya i avisar aquella mateixa nit.
        5. Amb els *hash*, provar contrasenyes a poc a poc: cauran les previsibles. Amb els secrets TOTP, calcular codis directament: s'han de tornar a fer tots. Amb les claus públiques, res.
