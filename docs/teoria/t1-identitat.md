# T1 · Què és la identitat digital

!!! abstract "En 1 minut"
    La teva identitat digital és el conjunt de dades amb què un sistema et reconeix: un nom, uns grups i una manera de demostrar que ets tu. Un **servei d'identitat** és qui guarda aquestes dades i respon, a totes les
    aplicacions de l'empresa, dues preguntes: «és qui diu?» i «què en sabem?».

## Un exemple de cada dia: l'hotel

Arribes a un hotel. A recepció passen quatre coses, i són les mateixes quatre que passen cada cop que obres el correu:

| A l'hotel | Com es diu en informàtica | Què vol dir |
| --- | --- | --- |
| «Soc la Marta Puig, tinc una reserva» | **Identificació** | Dir qui ets. Encara no demostra res: ho pot dir qualsevol |
| Ensenyes el DNI i miren la foto | **Autenticació** | Demostrar-ho |
| Et donen una targeta que obre la 204 i el gimnàs, però no la 205 | **Autorització** | Decidir què pots fer |
| La porta apunta quan s'ha obert i amb quina targeta | **Auditoria** o traçabilitat | Poder saber després què va passar |

Les quatre són diferents, i moltes confusions vénen de barrejar-les. L'exemple més clar: ensenyar el DNI demostra que ets la Marta, però **no et dona dret a entrar a la 205**. Un sistema que comprova molt bé qui ets i
després et deixa obrir-ho tot és un hotel on totes les targetes obren totes les portes.

??? info "Per anar més enllà: AAA, IAM i altres sigles"
    - **AAA** (*Authentication, Authorization, Accounting*) és el nom clàssic, i encara el fa servir RADIUS a les xarxes.
    - **IAM** (*Identity and Access Management*) és tota la disciplina: persones, processos i eines.
    - Dins d'IAM se solen separar: **AM** (entrada i sessions: Keycloak, Entra ID, Okta), **IGA** (altes, baixes, aprovacions i revisions), **PAM** (comptes amb privilegis) i **CIAM** (clients d'una web, no treballadors).
    - En anglès s'escurcen **authn** (autenticació) i **authz** (autorització). Una sola lletra, i molts errors.
    - En català i castellà, *autenticar* i *autentificar* són el mateix; *acreditar* s'acosta més al sentit legal.

## Què hi ha dins d'un compte

Un compte no és una persona. És una **fitxa** que la representa. La de la Marta podria dir:

| Dada | Exemple | Per a què |
| --- | --- | --- |
| Identificador únic | `3a5e8fdb-a68c-…` | No canvia mai, encara que ella es canviï el nom |
| Nom d'usuari | `marta.puig` | El que escriu per entrar |
| Atributs | Nom, correu, departament, telèfon | Omplir formularis i prendre decisions |
| Grups | `g-intranet`, `g-tiquets` | Donar permisos |
| Credencials | Contrasenya, mòbil, passkey | Demostrar que és ella |
| Estat | Actiu, desactivat, bloquejat | Obrir o tancar l'aixeta |

La primera fila sembla un detall d'informàtics i no ho és. Si una aplicació reconeix la Marta pel correu, i un dia el seu correu es dona a una altra Marta, la nova **hereta els fitxers de l'antiga**. Ha passat moltes
vegades. Per això el que identifica ha de ser un número sense significat, que no es reaprofiti mai.

??? info "Per anar més enllà: identificadors a cada sistema"
    | Sistema | Identificador que no canvia | El que es veu |
    | --- | --- | --- |
    | Active Directory | `objectGUID` i `objectSid` | `sAMAccountName`, `userPrincipalName` |
    | Entra ID | `oid`, dins del tenant `tid` | `userPrincipalName` |
    | OpenID Connect | `sub`, **sempre junt amb** `iss` | `preferred_username`, `email` |
    | Linux | UID, un número | El nom d'usuari |

    Dos detalls que costen incidents. Primer: l'estàndard d'OpenID Connect diu que només la parella `iss` + `sub` és única; guiar-se per `email` és un error de seguretat conegut. Segon: a Linux, els fitxers guarden el **UID** i no
    el nom. Si esborres un usuari i el sistema reaprofita el número, el nou n'és propietari.

## El directori: la llista bona

El **directori** és on viuen aquestes fitxes. Imagina't la guia de telèfons de l'empresa, però que també sap de quins grups és cadascú i que totes les aplicacions poden consultar.

Sense directori, cada aplicació té la seva pròpia llista. Amb deu aplicacions, la Marta té deu fitxes, i passa això:

- El primer dia algú l'ha de donar d'alta deu vegades. Sempre se n'oblida una.
- Ella té deu contrasenyes. Acaba fent-ne servir una de sola a tot arreu, o apuntant-les.
- Quan es canvia el cognom, n'hi ha set que el tenen bé i tres que no.
- Quan plega, algú n'ha d'esborrar deu. **Se n'esborren vuit.** Les altres dues són portes obertes que ningú recorda.

Amb un directori n'hi ha **una**, i la resta la consulten. D'això se'n diu tenir **una sola font de veritat**, i és la idea més important d'aquesta pàgina.

!!! example "La pregunta que ho aclareix tot"
    Si demà la Marta es canvia el cognom, **en quants llocs s'ha de tocar?** Si la resposta és «en un», l'empresa té la identitat endreçada. Si és «depèn», no.

??? info "Per anar més enllà: directori i base de dades no són el mateix"
    Un directori està fet per **llegir-se molt i escriure's poc**, i guarda les dades en forma d'arbre. LDAP és el protocol per consultar-lo. Una entrada es reconeix pel seu camí complet, el *Distinguished Name*:

    ```text
    CN=Marta Puig,OU=Persones,OU=Empresa,DC=empresa,DC=lab
    ```

    De dreta a esquerra: domini, carpeta, subcarpeta i persona. Una cerca LDAP demana tres coses: per on començar (*base*), fins on baixar (*scope*) i què buscar (*filter*), com `(&(objectClass=user)(department=Vendes))`.

    La font de veritat no té per què ser el directori. En empreses grans ho és **recursos humans**: si no hi ha contracte, no hi ha compte. El directori n'és el primer destinatari.

## Per a què serveix tot això

La seguretat és el motiu que més surt, però no és l'únic, ni el que acostuma a convèncer la direcció.

| Per a… | Què hi guanya |
| --- | --- |
| **La Marta** | Una contrasenya en lloc de deu. El primer dia ho té tot a punt |
| **Informàtica** | Menys trucades de «no recordo la contrasenya». Altes i baixes en minuts |
| **Recursos humans** | Un sol avís quan algú arriba o marxa |
| **La direcció** | Saber qui té accés a què, i poder-ho demostrar en una auditoria |
| **La seguretat** | Un sol lloc on exigir el segon factor, i un sol lloc on tallar |

I què costa? Hi ha tres menes de cost que val la pena dir abans de començar:

1. **Tots els ous en un cistell.** Si el servei d'identitat cau, no entra ningú enlloc. Si algú se'n fa amo, té totes les claus. S'ha de protegir més que cap altra cosa, i tenir un pla per si falla.
2. **Feina de connectar.** Cada aplicació s'hi ha d'enganxar. Les antigues, de vegades, no poden.
3. **Endreçar la casa.** Abans de centralitzar cal saber qui hi ha. Sempre apareixen comptes que ningú sap de qui són.

!!! tip "Centralitzar no és la part difícil"
    La part difícil és **decidir**: qui aprova un accés, qui avisa d'una baixa, quant de temps es guarda un compte. Cap programa ho decideix per tu. Una eina cara amb processos dolents només fa els errors més de pressa.

## Tres malentesos habituals

| Es diu… | En realitat… |
| --- | --- |
| «Som petits, no ens cal» | Amb 15 persones i 8 aplicacions ja hi ha 120 comptes per controlar. El que canvia és l'eina, no la necessitat |
| «Ja tenim contrasenyes fortes» | Això és autenticació. No diu res de qui pot obrir què, ni de qui va marxar fa un any |
| «Si centralitzem i ens roben una clau, ho perdem tot» | Cert si aquesta clau és només una contrasenya. Per això una sola entrada i segon factor van **sempre junts** |

??? question "Preguntes de repàs"
    1. A l'aeroport, quina part és identificació, quina autenticació i quina autorització? Pensa en el nom de la reserva, el DNI i la targeta d'embarcament.
    2. Una empresa té directori, però el programa de nòmines té la seva pròpia llista d'usuaris. Quin risc hi ha el dia d'una baixa?
    3. Per què és mala idea que una aplicació reconegui la gent pel correu electrònic?
    4. *(Més difícil)* Dues empreses es fusionen, i cadascuna té una `marta.puig`. Què es pot ajuntar i què no?

    ??? success "Respostes"
        1. El nom és identificació; el DNI amb la foto, autenticació; la targeta d'embarcament, autorització: diu a quin avió pots pujar, no qui ets.
        2. Que es desactivi al directori i continuï activa a nòmines. Ningú se n'adona, perquè «ja està donada de baixa».
        3. El correu canvia i es pot tornar a donar. La persona nova heretaria les dades de l'antiga.
        4. El nom d'usuari xoca i se n'ha de canviar un. Els identificadors interns són diferents i no xoquen. Els permisos no s'han de sumar: que es diguin igual no vol dir que siguin la mateixa persona.
