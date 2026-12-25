# Lab 1 · La baixa de la Marta

!!! abstract "En 1 minut"
    La Marta plega avui a les 14 h. A les 14.01 no ha de poder obrir res. Ho faràs, ho **mesuraràs**, i descobriràs que desactivar el compte no n'hi ha prou. Temps: 2 hores, en parelles.

## Part 1 · Què passa si només desactives

Una persona fa de Marta, amb la intranet i els tiquets oberts. L'altra administra.

1. A `dc01`: `Disable-ADAccount marta.puig`. Apunta l'hora.
2. La Marta recarrega les dues pàgines cada minut, durant cinc minuts.
3. En un altre navegador, prova d'entrar de nou com la Marta.

| | Entrar de nou | Intranet | Tiquets |
| --- | --- | --- | --- |
| Hora 0 | | | |
| +1 min | | | |
| +5 min | | | |

??? success "El que va sortir a les proves"
    No pot entrar de nou des del primer segon. Però **continua dins de les dues aplicacions**. Cada aplicació té la seva sessió i no torna a preguntar.

Torna-la a activar i espera un minut.

## Part 2 · La baixa ben feta

=== "1 · Domini"
    ```powershell
    .\04-baixa.ps1 marta.puig
    ```

    Apunta els grups que tenia, la desactiva i li treu els permisos.

=== "2 · Sessions"
    ```bash
    ./05-baixa.sh marta.puig
    ```

    ```text
    · Sessions obertes abans:
      10.10.10.101  https://tiquets.empresa.lab/mellon/metadata, intranet
    · Tancar-les totes, i avisar les aplicacions que en saben
    · Esborrar les claus que tenia a Keycloak (codis i passkeys)
    · Sessions obertes ara: 0
    · Estat segons el domini: enabled=false
    ```

=== "3 · Comprovar"
    Recarrega les dues pàgines. Quina continua oberta? I mira què en diu Keycloak:

    ```bash
    sudo journalctl -u keycloak | grep 'not been logged out'
    ```

??? success "El que va sortir a les proves"
    La **intranet** la fa fora: Keycloak l'avisa directament (*back-channel logout*). Els **tiquets** no: el tancament de SAML passa pel navegador de la persona, i la Marta no hi col·laborarà. Keycloak ho sap i ho
    escriu: `Some clients have not been logged out for user marta.puig`.

## Part 3 · I els tiquets?

Proposa **dues** maneres de tancar aquest forat i digues què costa cadascuna. Aplica'n una i torna a mesurar.

??? success "Algunes solucions"
    - **Sessió més curta**: `MellonSessionLength 900`. Fàcil. La gent torna a passar per Keycloak cada quart d'hora, sense escriure res si hi té la sessió oberta. El forat queda en 15 minuts.
    - **Reiniciar el servei**: `systemctl restart httpd` buida les sessions de tothom. Per a una urgència.
    - **Passar els tiquets a OpenID Connect** amb *back-channel logout*. La solució bona, si l'aplicació ho permet.

## L'ordre importa

En una prova vam desactivar l'Anna i la vam **moure** a la carpeta `Baixes` abans de tancar les sessions:

```text
ERROR: Keycloak no coneix «anna.soler»
```

I l'Anna, mentrestant, encara era a la intranet. Keycloak només mira a `Persones`: en moure-la, la perd de vista i ja no li pots tancar res. **Primer sessions, i l'endemà, la carpeta.**

## Lliurament

1. Les dues taules amb hores reals, abans i després.
2. Una **llista de comprovació de baixa** d'una pàgina, amb ordre, responsable i com es comprova. Ha d'incloure coses que no són al laboratori: portàtil, claus, correu, contrasenyes compartides.
3. Un missatge de cinc línies per a recursos humans: què necessites que t'avisin, i quan.

| Criteri | Pes |
| --- | --- |
| Mesures reals i ben explicades | 30 % |
| El forat de SAML tancat i comprovat | 30 % |
| La llista la pot seguir una altra persona | 25 % |
| El missatge s'entén sense saber informàtica | 15 % |
