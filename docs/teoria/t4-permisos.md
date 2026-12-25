# T4 · Què pots fer

!!! abstract "En 1 minut"
    Saber qui ets no vol dir deixar-te fer-ho tot. L'autorització decideix **què** pot fer cadascú. La norma és senzilla de dir i difícil de mantenir: **cadascú, els permisos justos per a la seva feina, i només mentre la
    faci**.

## Un exemple de cada dia: les claus d'un institut

En un institut hi ha molts panys: aules, taller, secretaria, sala de servidors. Es pot fer de tres maneres:

| Manera | Què passa |
| --- | --- |
| Una clau mestra per a tothom | Còmode el primer dia. Quan falta un portàtil, pot haver estat qualsevol dels 80 |
| Una clau diferent per a cada pany, i un full amb qui té què | Exacte, però amb 80 persones i 40 panys ningú té el full al dia |
| **Claus per funció**: joc de professor de taller, joc de secretaria, joc de neteja | Quan arriba algú nou, rep el joc de la seva feina. Quan marxa, el torna |

La tercera és la que fa servir gairebé tothom, i té nom: **permisos per rol**.

## Persones, grups i permisos

L'error més comú és donar permisos **a persones**. Funciona amb cinc. Amb cinquanta, ningú sap per què en Pere pot obrir les nòmines, i ningú gosa treure-l'hi «per si de cas».

La manera bona posa una peça al mig:

```text
   PERSONES            GRUPS (funcions)              PERMISOS
   Marta ───────┐
   Anna  ───────┼────▶ Atenció al client ──────────▶ Tiquets: llegir i respondre
   Pere  ──┐    │
           └────┼────▶ Comptabilitat ───────────────▶ Factures: llegir i escriure
   Anna  ───────┘                      └────────────▶ Banc: només consultar
```

- Els **permisos** es donen al grup, un cop, i algú els ha pensat.
- Les **persones** entren i surten dels grups.
- La pregunta «per què la Marta pot obrir els tiquets?» té resposta: «perquè és d'Atenció al client».

??? info "Per anar més enllà: ACL, RBAC, ABAC i ReBAC"
    | Model | Decideix segons… | Exemple | Bé per a | Pega |
    | --- | --- | --- | --- | --- |
    | **ACL** | Una llista a cada objecte | Els permisos d'una carpeta | Fitxers | Ningú veu el conjunt |
    | **RBAC** | El rol de la persona | «Comptabilitat pot escriure factures» | Empreses | Explosió de rols |
    | **ABAC** | Atributs i context | «Si el departament coincideix i és horari laboral» | Normes fines | Costa saber **per què** s'ha dit que no |
    | **ReBAC** | Relacions | «Pots editar-ho si ets de l'equip que és propietari de la carpeta» | Documents compartits, com Google Drive | Cal un motor específic |

    L'explosió de rols és real: *Comptabilitat-Girona-només-lectura-temporal*. Quan hi ha més rols que persones, el model ha fallat. La majoria de llocs acaben amb RBAC per a la base i uns quants atributs per al context.

    A Windows, el patró clàssic és **AGDLP**: comptes (*Accounts*) dins de grups globals (*Global*), dins de grups locals de domini (*Domain Local*), que reben els permisos (*Permissions*). Els globals diuen **qui és** la gent; els locals, **a què** donen accés.

## El mínim permís

El **principi de mínim privilegi** diu: el mínim permís, sobre el mínim de coses, durant el mínim de temps.

No és desconfiança cap a la Marta. És que un dia el seu ordinador es pot infectar, o pot clicar on no toca, i aleshores **el que ella pot fer ho pot fer algú altre**. Els seus permisos són la mida del problema.

| Si el compte de la Marta… | I cau, es perd… |
| --- | --- |
| Pot llegir els tiquets | Els tiquets |
| Pot llegir i esborrar totes les carpetes | L'empresa, una setmana |
| És administradora «perquè així pot instal·lar una impressora» | **Tot** |

La tercera fila no és una exageració. És com comencen molts incidents greus: un permís enorme, donat un divendres per sortir del pas, i que ningú va treure.

### El permís que s'acumula

La Marta va començar a Atenció al client. Després va passar a Comptabilitat, i després a Compres. A cada canvi li van **donar** el que necessitava. Ningú li va **treure** el d'abans. Al cap de cinc anys pot fer comandes, aprovar-les i pagar-les.

No ha fet res dolent. Però ara una sola persona, o qui li prengui el compte, pot inventar-se un proveïdor i pagar-li. D'aquí surten dues normes més:

- **Separació de funcions**: qui demana no aprova, i qui aprova no paga.
- **Revisió periòdica**: cada sis mesos, el responsable de cada grup mira la llista i diu qui hi sobra. Deu minuts per grup. És de les mesures més barates que hi ha.

??? info "Per anar més enllà: fer que una revisió serveixi"
    Les revisions fallen perquè la gent ho aprova tot: són 200 línies amb noms com `GG_FIN_RW_02`. Ajuda:

    - Que la llista digui **què permet** el grup, amb paraules.
    - Mostrar l'**última vegada que s'ha fet servir**. Sis mesos sense ús és un bon motiu per treure-ho.
    - Que **no respondre** vulgui dir treure, avisant abans.
    - Que la faci qui coneix la feina, no informàtica.
    - Guardar-ne prova: qui, quan i què. És el que demana un auditor.

    La separació de funcions es pot vigilar amb una taula de parelles prohibides. Amb un directori és una consulta: qui és **alhora** a `g-crea-proveidors` i `g-paga`?

## Els comptes amb privilegis

Alguns comptes poden canviar els altres. Són les claus de la caixa de les claus, i es tracten d'una altra manera:

| Norma | Per què |
| --- | --- |
| L'administrador té **dos comptes**: un per al correu i un altre per administrar | Un correu trampós arriba al compte que no pot fer mal |
| Comptes **amb nom**, mai «admin» compartit | Si no, el registre diu «ha estat l'admin», i en són quatre |
| Segon factor que no es pugui fer dir | És el compte que més val la pena atacar |
| Permisos **una estona**, i no per sempre | Vuit hores de risc a l'any en lloc de 8.760 |
| Un equip a part per administrar | Que l'ordinador de navegar no sigui el de les claus |
| Menys de cinc persones | Si en són vint, ja no és un privilegi |

??? info "Per anar més enllà: nivells, JIT i PAM"
    - **Model per nivells** (*tiering*): nivell 0, el que controla identitats (controladors de domini, autoritat de certificats, **el servidor de Keycloak**, l'agent de sincronització amb el núvol); nivell 1, servidors; nivell 2, equips. Un
      compte d'un nivell **no inicia mai la sessió** en un de més baix, perquè hi deixaria credencials.
    - Què és de nivell 0 sovint sorprèn: les còpies de seguretat del domini, l'hipervisor on viu el controlador i l'eina que hi instal·la programes també ho són.
    - **JIT** (*Just in Time*): el permís es demana, s'aprova i caduca. A Entra ID és PIM; a Active Directory, la pertinença a grups amb caducitat.
    - **JEA** (*Just Enough Administration*): PowerShell remot amb només unes ordres.
    - **PAM**: una caixa forta de contrasenyes privilegiades, que les canvia després de cada ús i en grava la sessió.
    - **LAPS**: una contrasenya d'administrador local diferent a cada Windows. Evita que un equip obri tots els altres.

## On es decideix

Al festival, qui decideix si la teva polsera serveix a la barra VIP? Pot ser la **taquilla**, que no te la dona, o la **barra**, que mira el color. En informàtica passa igual, i no aclarir-ho deixa forats:

- El proveïdor d'identitat **diu** que ets del grup `g-tiquets`.
- L'aplicació ha de **mirar-ho**. Si ningú li ha dit que ho miri, deixa entrar qualsevol persona de l'empresa.

És l'error més freqüent quan es connecta una aplicació nova: tothom comprova que qui ha d'entrar **entra**, i ningú comprova que qui no ha d'entrar **no entra**. Prova sempre els dos casos. Al nostre laboratori hi ha en Joan, que té compte i contrasenya
bona, i no ha de poder obrir res.

??? info "Per anar més enllà: PDP, PEP i l'autorització fina"
    La literatura separa qui **decideix** (*Policy Decision Point*) de qui **aplica** la decisió (*Policy Enforcement Point*). Confiar només en el menú és no aplicar-la: amagar el botó «Esborra» no impedeix cridar l'adreça que esborra. La comprovació ha de ser al servidor, a cada
    petició i **per a cada objecte**: que la Marta pugui veure factures no vol dir que pugui veure la 1043.

    Els grups dins del token tenen un límit: queden **congelats** fins que caduca, i una persona amb 300 grups fa un token enorme. Per això hi ha motors que ho decideixen fora de l'aplicació (Open Policy Agent, Cedar, OpenFGA).

??? question "Preguntes de repàs"
    1. En un hospital, una metgessa pot veure historials. Ha de poder veure els de tots els pacients? Quin model hi ajudaria?
    2. Informàtica proposa treure permisos d'administrador als equips. La gent protesta. Dona dos arguments que entengui algú de vendes.
    3. Què és més perillós: vint persones que poden **llegir** una carpeta o una que la pot **esborrar**?
    4. Una aplicació nova funciona amb l'entrada única a la primera. Quina prova falta?
    5. *(Més difícil)* Per què el servidor on s'executa Keycloak és tan delicat com un controlador de domini?

    ??? success "Respostes"
        1. No: els dels pacients que porta. RBAC sol no arriba, perquè el rol «metgessa» és igual per a tots. Cal un atribut o una relació: «és el seu pacient». I un accés d'urgència, que quedi registrat.
        2. Que un correu dolent no podrà instal·lar res amb el seu compte, i que l'ordinador anirà bé més temps. I que per a allò que necessitin hi haurà una manera ràpida de demanar-ho.
        3. Depèn del que hi hagi: si són dades de salut, llegir; si és feina sense còpia, esborrar. La pregunta bona és quin dels dos es pot desfer.
        4. Entrar amb una persona que **no** hauria de poder.
        5. Perquè qui el controla pot dir «soc la directora» a totes les aplicacions, i elles se'n refien. No li cal cap contrasenya.
