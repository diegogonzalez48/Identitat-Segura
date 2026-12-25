# T5 · La vida d'un compte

!!! abstract "En 1 minut"
    Un compte neix, canvia i ha de morir. Les empreses fan bé el naixement, perquè si no la persona no pot treballar i es queixa. La mort no la reclama ningú, i per això és on es falla. I hi ha molts comptes que **no són de cap persona**.

## Un exemple de cada dia: les claus de casa

Quan entra a viure algú a casa, li fas claus. Quan se'n va, les hi demanes… si te'n recordes. Tothom coneix algú que encara té les claus d'un pis on va viure fa anys. No perquè vulgui robar: perquè **ningú les hi va demanar**.

En una empresa passa igual, amb una diferència: les claus digitals no fan bony a la butxaca. No es veuen, i no s'enyoren.

## Els tres moments

| Moment | Què s'ha de fer | Què sol sortir malament |
| --- | --- | --- |
| **Alta** | Crear el compte, donar els grups de la feina, activar el segon factor amb la persona al davant | Es copia el compte «d'en Pere, que fa el mateix», amb cinc anys de permisos acumulats |
| **Canvi** | Donar el que toca ara **i treure el d'abans** | La segona meitat no es fa |
| **Baixa** | Desactivar, tancar sessions, recuperar aparells, traspassar fitxers | Ningú avisa informàtica |

En anglès en diuen *joiner, mover, leaver*. El **canvi** és el més oblidat dels tres, perquè no hi ha ni una persona que esperi ni una que marxi.

### Per què falla la baixa

Gairebé mai és un problema tècnic. És de comunicació: recursos humans ho sap dilluns, informàtica se n'assabenta quan algú demana el portàtil, tres setmanes després. La solució comença amb una pregunta que no té res d'informàtica: **qui avisa, a qui i quan?**

Una baixa ben feta té un **ordre**:

1. **Abans de l'hora**: saber quins accessos té i qui es queda la feina.
2. **A l'hora**: desactivar el compte, a tot arreu on calgui.
3. **Tot seguit**: tancar les sessions obertes. Desactivar no ho fa ([T3](t3-una-entrada.md)).
4. **El mateix dia**: portàtil, mòbil, targetes. I **canviar les contrasenyes compartides** que coneixia.
5. **Els dies següents**: traspassar fitxers i correu, amb criteri i avisant.
6. **Passat el termini**: esborrar.

!!! warning "Desactivar no és esborrar"
    Primer es desactiva. Esborrar trenca coses: fitxers sense propietari, registres que ja no diuen qui era, i cap marxa enrere si ha estat un error. S'esborra quan passa el termini que hagi decidit l'organització, i s'ha d'esborrar: guardar dades de
    qui va marxar fa deu anys tampoc no és correcte.

??? info "Per anar més enllà: automatitzar amb SCIM"
    **SCIM 2.0** (RFC 7643 i 7644) és un estàndard perquè un sistema creï, modifiqui i desactivi comptes en un altre, amb una API senzilla:

    ```http
    PATCH /scim/v2/Users/3a5e8fdb
    Content-Type: application/scim+json

    {"schemas": ["urn:ietf:params:scim:api:messages:2.0:PatchOp"],
     "Operations": [{"op": "replace", "path": "active", "value": false}]}
    ```

    Compte amb una confusió habitual: SAML i OpenID Connect **creen el compte quan entres** (*Just in Time*), però ningú els avisa quan marxes. Sense SCIM, l'aplicació conserva la fitxa, les dades i, de vegades, claus d'API que **encara funcionen**. L'entrada única tanca la porta
    principal; SCIM treu el nom de la bústia.

    Ordre ideal: recursos humans → directori → aplicacions. I una **conciliació** periòdica: comparar la llista de cada aplicació amb la del directori i mirar què sobra.

??? info "Per anar més enllà: casos que trenquen el procés"
    - **Externs i becaris**: no són a recursos humans. Solució: data de caducitat obligatòria i un responsable intern amb nom.
    - **Excedències i baixes mèdiques llargues**: desactivar sense donar de baixa. Cal un estat intermedi.
    - **Qui torna**: compte nou o l'antic? Si és l'antic, amb els grups buits.
    - **Baixa conflictiva**: l'ordre canvia. Es talla **durant** la reunió, no després, i es conserven els registres.
    - **La persona d'informàtica**: sap contrasenyes d'aparells, comptes d'emergència i claus. És la baixa més llarga de totes i s'ha de tenir escrita **abans**.
    - **Sincronització amb el núvol**: triga. En una urgència, es talla a les dues bandes.

## Els comptes oblidats

Un **compte orfe** és el que no té ningú al darrere: la persona va marxar, el projecte va acabar, era «de prova». Són els preferits de qui vol entrar sense fer soroll: ningú els mira, ningú rebrà l'avís del segon factor i ningú es queixarà si algú els fa servir.

Com es troben? Buscant **qui no ha entrat en 90 dies** i preguntant. No cal cap eina cara: és una consulta al directori i una tarda.

## Els comptes que no són persones

La còpia de seguretat que es fa sola a les tres de la nit també necessita un compte. I la impressora que envia correus, i el programa que llegeix el directori. En moltes organitzacions n'hi ha **més que persones**, i estan molt pitjor cuidats:

| | Compte d'una persona | Compte d'un programa |
| --- | --- | --- |
| Segon factor | Sí | Normalment no pot |
| Si es fa servir a les tres de la nit | Sospitós | Normal |
| Quan caduca la contrasenya | Es canvia | «No la toquis, que es trenca» |
| On és la contrasenya | Al cap o al gestor | En un fitxer, un guió, un correu antic |
| Qui se'n fa càrrec | La persona | Ningú ho recorda |

Quatre normes que ho arreglen gairebé tot:

1. **Un compte per programa.** Mai el d'una persona. Si no, el dia que la persona marxa, s'atura la còpia.
2. **Un responsable amb nom** i una frase que digui per a què serveix.
3. **El permís just.** Qui només llegeix, que només pugui llegir.
4. **Cap contrasenya escrita dins del programa.** Que les demani a un lloc segur o, millor encara, que no en tingui.

??? info "Per anar més enllà: identitats de màquina sense contrasenya"
    | On | Solució | Què hi guanyes |
    | --- | --- | --- |
    | Windows | **gMSA**: el domini canvia la contrasenya sol, i només la llegeixen els servidors autoritzats | Ningú la sap |
    | Linux | `LoadCredential` de systemd, o un gestor de secrets com OpenBao | El secret no és al fitxer del servei |
    | Núvol | Identitat administrada (*managed identity*, rols d'IAM) | No hi ha secret |
    | GitHub Actions i semblants | **Federació OIDC**: el flux es presenta amb un token curt i signat | Cap clau guardada |
    | Entre serveis | mTLS, SPIFFE/SPIRE | Cada procés té identitat pròpia |

    El patró és el mateix de les passkeys: deixar de **guardar** un secret i passar a **demostrar** qui ets.

    A Active Directory, un compte de servei amb contrasenya feble i un SPN és un problema conegut: qualsevol usuari del domini pot demanar-ne un tiquet i provar contrasenyes a casa seva. Amb gMSA, que en té una de molt llarga i a l'atzar, deixa de ser viable.

### I els agents d'intel·ligència artificial?

Són la novetat. Un agent que llegeix el teu correu i et reserva reunions actua **en nom teu**, i no és ni una persona ni un programa que faci sempre el mateix. Les preguntes, en canvi, són les de sempre: amb quina identitat ho fa, quins permisos té, on queda apuntat i
com se li tallen. La mala pràctica també és coneguda: donar-li el teu usuari i la teva contrasenya. Ha de tenir **identitat pròpia, permisos petits i caducitat**, i el que no es pugui desfer ho ha d'aprovar una persona.

## Les dades de les persones

Un sistema d'identitat sap quan entres, des d'on i què obres. És molta informació. Serveix per protegir-te, i també es podria fer servir per vigilar-te. Cal decidir i **explicar**:

- Quines dades es guarden, i per a què. Si no hi ha un per a què, no es guarden.
- Quant de temps. El registre de fa sis anys no protegeix ningú.
- Qui els pot mirar, i que mirar-los **també quedi apuntat**.

??? question "Preguntes de repàs"
    1. Per què copiar el compte d'un company és una mala manera de fer una alta?
    2. La Marta plega divendres a les 14 h. Escriu qui ha de fer què, i a quina hora, sense fer servir cap paraula tècnica.
    3. Una còpia de seguretat deixa de funcionar el dia que marxa en Joan, d'informàtica. Què ha passat?
    4. Quina diferència hi ha entre la baixa en una aplicació amb entrada única i sense SCIM, i una altra que en té?
    5. *(Més difícil)* Trobes un compte `prova2` que va entrar ahir a les 4 h. Quins són els teus tres primers passos, i què **no** faries?

    ??? success "Respostes"
        1. Copies també els permisos acumulats i les excepcions, que ningú ha revisat.
        2. Ha de sortir recursos humans avisant **abans**, algú que talla a l'hora, algú que recull el portàtil i qui es queda la feina. Si només hi surt informàtica, falta gent.
        3. Que la còpia es feia amb el compte personal d'en Joan. Calia un compte propi per a la còpia.
        4. Sense SCIM no hi pot entrar, però la fitxa, les dades i potser alguna clau continuen allà. Amb SCIM, l'aplicació se n'assabenta i ho desactiva.
        5. Desactivar-lo, guardar els registres (des d'on, què ha tocat) i avisar. **No** esborrar-lo: perdries les pistes.
