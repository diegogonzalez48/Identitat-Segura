# T6 · Confiança zero, núvol i normes

!!! abstract "En 1 minut"
    Abans hi havia un mur: a dins, els bons; a fora, els dolents. Amb el teletreball, el núvol i els mòbils, el mur ja no envolta res. La **identitat** ha passat a ser el control principal, i les lleis demanen poder demostrar que està ben portada.

## Un exemple de cada dia: el castell i l'aeroport

Un **castell** té una muralla i una porta ben vigilada. Un cop a dins, vas on vols. Si algú s'hi cola, ho té tot.

Un **aeroport** funciona d'una altra manera. Et miren a l'entrada, al control, a la porta d'embarcament i a l'avió. Hi ha zones per a passatgers, per a treballadors i per a tripulació. Que ja siguis a dins **no et dona dret** a passar a la següent.

Les xarxes d'empresa s'han fet durant anys com un castell: si estaves connectat a l'oficina, eres de confiança. El model d'ara és l'aeroport, i se'n diu **confiança zero** (*Zero Trust*).

## Què vol dir confiança zero

No vol dir no refiar-se de la gent. Vol dir que **ser a dins no és una prova**. Cada accés es comprova pel que és: qui, des de quin aparell, a què i en quin moment.

| Idea | A la pràctica |
| --- | --- |
| **Comprovar sempre** | Entrar a la intranet demana identificar-se igual des de l'oficina que des de casa |
| **Mínim permís** | La Marta pot obrir els tiquets, no «tota la xarxa» |
| **Pensar que ja han entrat** | Si cau un equip, que no arrossegui els altres. I que es noti |

No es compra. Cap producte es diu «confiança zero» i ho resol, encara que la publicitat ho digui. És una manera de dissenyar, i es fa a trossos: primer la identitat, després els aparells, després la xarxa.

??? info "Per anar més enllà: NIST SP 800-207"
    El document de referència descriu un **motor de decisió** que rep senyals (identitat, estat de l'equip, sensibilitat del recurs, comportament) i un **punt d'aplicació** que obre o talla la connexió. Alguns dels seus principis:

    - L'accés es dona **per sessió**, i no per sempre.
    - Tota la comunicació es protegeix, vingui d'on vingui.
    - La política és dinàmica i té en compte l'estat observable del client.
    - Es recull tota la informació possible per millorar la decisió.

    El motor passa a ser crític: si cau, no entra ningú; si el controlen, ho controlen tot. La confiança zero no elimina la confiança, la **concentra** en un lloc que es pot vigilar. Una VPN que et deixa a dins de tota la xarxa és el model antic amb una porta més llarga; un accés per
    aplicació (ZTNA o un servidor intermediari que comprova identitat) és el nou.

## Accés condicional: normes amb seny

Tractar tots els accessos igual és molest i poc segur. El que fan els serveis grans és mirar el **context** i demanar més quan la situació és estranya:

| Situació | Resposta raonable |
| --- | --- |
| La Marta, al seu portàtil, dimarts a les 10 h | Entra, sense molestar-la |
| La Marta, en un ordinador que no s'ha vist mai | Segon factor |
| La Marta, des de Girona, i deu minuts després des d'un altre continent | Aturar-ho i avisar |
| Una administradora, sempre | Clau que no es pugui fer dir, i equip de l'empresa |

És com un bon conserge: a tu, que hi vius, et saluda. A qui no coneix, li pregunta.

El preu és que les normes s'encavallen i algú es queda fora un dilluns al matí. Per això es proven abans en mode d'observació, i sempre hi ha **comptes d'emergència**: un parell, molt protegits, guardats, exclosos de les normes, i que si es fan servir **fan
sonar l'alarma**.

## A casa o al núvol

El servei d'identitat pot ser als teus servidors, als d'un altre, o a mitges.

| | A casa (AD, Keycloak) | Al núvol (Entra ID, Google, Okta) | Híbrid |
| --- | --- | --- | --- |
| És com… | Tenir cotxe | Agafar taxi | Cotxe entre setmana, taxi el dissabte |
| Pagues | Servidors i **hores** | Per persona i mes | Una mica de tot |
| Si es trenca | L'arregles tu | L'arreglen ells, i tu esperes | Depèn de quina banda |
| Sense internet | Funciona | No | A mitges |
| Les dades | A casa | A casa d'un altre, amb contracte | A les dues bandes |
| Qui vigila els atacs | Tu | Un equip enorme, dia i nit | Tothom, i de vegades ningú |

El model **híbrid** és el més estès a les empreses mitjanes, sovint sense haver-ho triat: ja hi havia un domini i un dia van arribar el correu i les reunions en línia. La seva regla d'or: **les persones es creen en un sol costat**, i l'altre les copia.

!!! tip "«El núvol és més segur?»"
    El proveïdor protegeix **el servei**: els edificis, els servidors, les actualitzacions. Tu continues responent de **la configuració**: qui hi entra, amb quin segon factor, qui és administrador i què es comparteix. La majoria d'ensurts no són perquè hagi fallat el núvol, sinó
    perquè ningú va activar el segon factor.

??? info "Per anar més enllà: dependència i sortida"
    Preguntes que es fan tard:

    - **Sortida**: podem exportar persones i grups? Les contrasenyes no surten gairebé mai, i les passkeys tampoc: estan lligades al domini on es van crear. Canviar de proveïdor vol dir tornar-les a registrar.
    - **Estàndards**: amb OIDC, SAML i SCIM es canvia de proveïdor aplicació per aplicació. Amb connectors propis, es torna a començar.
    - **Punt feble de l'híbrid**: el servidor que sincronitza. Té permisos a les dues bandes, i s'ha de tractar com un controlador de domini.
    - **Jurisdicció**: on és l'empresa importa tant com on és el servidor. És el nucli del debat sobre **sobirania digital** a les administracions europees.
    - **Domini propi**: si el domini de correu caduca i el registra algú altre, pot rebre els correus de recuperació. És una pèrdua d'identitat de l'empresa sencera.

## Què demanen les normes

Cap norma diu «instal·leu Keycloak». Demanen **resultats**: que cadascú accedeixi només al que li toca, i que ho puguis demostrar.

| Norma | A qui | Què en toca aquí |
| --- | --- | --- |
| **RGPD** | Tothom que tracta dades personals | Mesures adequades al risc (article 32). Un compte antic que permet veure dades de clients pot ser un incompliment, encara que ningú l'hagi fet servir |
| **ENS** (RD 311/2022) | Administracions públiques i els seus proveïdors | Un grup sencer de mesures, `op.acc`: identificació, requisits d'accés, separació de funcions, gestió de drets i autenticació. Més exigents com més alta és la categoria |
| **NIS2** (Directiva 2022/2555) | Entitats importants i essencials | L'article 21 parla expressament de control d'accés i d'autenticació multifactor |
| **ISO/IEC 27001** | Qui s'hi vol certificar | Identitats, drets d'accés i accés privilegiat, dins de l'annex A |

A desembre de 2026, Espanya encara **no ha transposat NIS2**: la llei continua en avantprojecte. La directiva existeix i la Comissió ha portat Espanya al Tribunal de Justicia de la UE, però les obligacions concretes per a cada empresa sortiran de la llei espanyola. Aquesta frase s'ha de
revisar cada curs.

Per a una organització petita, complir vol dir sobretot poder respondre aquestes preguntes **amb un paper a la mà**:

- [ ] Qui té accés a les dades de clients o alumnes? Qui ho va aprovar?
- [ ] Quan vam revisar els permisos per última vegada?
- [ ] Quant vam trigar a tallar l'accés de l'última persona que va marxar?
- [ ] Qui és administrador, i tenen tots segon factor?
- [ ] Si demà falla el servei d'identitat, què fem?

!!! note "Això no és assessorament legal"
    És una orientació per a classe. En un cas real, ho ha de mirar qui porta la protecció de dades i els serveis jurídics.

## Per on començar

Una empresa sense res no ha de fer-ho tot. Aquest ordre dona el màxim de protecció amb el mínim de diners:

| Pas | Què | Cost |
| --- | --- | --- |
| 1 | **Segon factor** al correu i a tots els administradors | Gairebé res |
| 2 | Llista de qui té compte a cada lloc. Tancar els que sobren | Una setmana de feina |
| 3 | **Procés de baixa** escrit, amb un responsable | Una reunió |
| 4 | Separar els comptes d'administrar dels de cada dia | Un matí |
| 5 | Una sola llista i entrada única per a les aplicacions importants | Un projecte |
| 6 | Permisos per grup i revisió cada sis mesos | Constància |
| 7 | Passkeys, accés condicional i automatitzar altes i baixes | Un altre projecte |

Fixa't que els quatre primers **no necessiten cap producte nou**.

??? question "Preguntes de repàs"
    1. Explica la confiança zero a algú de la família, sense fer servir cap paraula d'informàtica.
    2. «Tenim VPN, per tant fem confiança zero.» Què li falta, a aquesta frase?
    3. Una gestoria de 8 persones té el correu a Microsoft 365 i cap servidor. Li cal un Active Directory?
    4. Per què els comptes d'emergència han de quedar fora de les normes, si són els més delicats? Com es compensa?
    5. *(Més difícil)* Un ajuntament vol passar d'un servei al núvol a un de propi per tenir les dades a casa. Quines tres coses li demanaries abans de dir que sí?

    ??? success "Respostes"
        1. Una bona resposta parla de l'aeroport, d'un hospital o d'un edifici d'oficines: ser a dins no et deixa entrar a tot arreu.
        2. Que la VPN diu **per on** entres, no què pots fer. Si un cop connectat arribes a tota la xarxa, és un castell amb una porta més lluny.
        3. No. Ja té directori: Entra ID. El que li cal és activar-hi el segon factor i tenir un procés de baixa.
        4. Perquè una norma mal posada no deixi fora tothom. Es compensa amb claus físiques, un lloc tancat, dues persones que ho sàpiguen i un avís immediat si algú els fa servir.
        5. Qui ho mantindrà, també a l'agost; una prova de còpia **restaurada**; i què passa si cau un dissabte. Si no hi ha resposta, les dades seran a casa, però més mal guardades.

## I ara?

Si has arribat fins aquí, ja tens el vocabulari i el criteri. Per veure-ho funcionar, comença per la [L0](../l00-identitat.md). Per ordenar les idees sense muntar res, fes el [lab 3](../labs/lab3-tria.md), que és una tria raonada per a tres
clients, i repassa les paraules al [full de referència](../annexos/xuleta.md).
