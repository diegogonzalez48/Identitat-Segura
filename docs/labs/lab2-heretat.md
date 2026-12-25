# Lab 2 · El regne heretat

!!! abstract "En 1 minut"
    L'administrador anterior ha marxat i t'ha deixat un Keycloak que «funciona». Revisa'l, ordena els problemes per gravetat i arregla'ls. Temps: 2 hores.

!!! danger "Mal configurat a propòsit"
    `heretat.json` és només per al laboratori. No l'importis mai en un servidor de debò. La connexió amb el domini hi ve desactivada, i no conté cap secret real.

## 1 · Importar-lo

```bash
/opt/keycloak/bin/kcadm.sh create realms -f exemples/lab2-heretat/heretat.json
```

## 2 · Mirar-lo tu primer

Abans de fer servir cap eina, passa 25 minuts per la consola del regne `heretat` i omple:

| Què he trobat | On és | Què podria passar | Gravetat |
| --- | --- | --- | --- |
| | | | |

Mira *Realm settings* (General, Login, Sessions, Events, Security defenses), *Clients*, *User federation* i *Authentication*.

## 3 · L'auditor

```bash
/opt/keycloak/bin/kcadm.sh create "realms/heretat/partial-export?exportClients=true" -o > heretat-ara.json
python3 exemples/auditor/audita.py heretat-ara.json
```

Compara. Què havies vist tu que ell no diu? Què t'havies deixat?

??? success "Els 19 avisos"
    ```text
    [ALT] Accepta connexions sense xifrar
    [ALT] No limita els intents de contrasenya
    [ALT] Qualsevol es pot crear un compte
    [ALT] El segon factor és voluntari: qui no l'ha activat, entra només amb la contrasenya
    [ALT] botiga: adreça de retorn massa oberta (*)
    [ALT] botiga: demana la contrasenya ella mateixa i se salta el segon factor
    [ALT] botiga: flux implícit, retirat per insegur
    [ALT] botiga: sense PKCE
    [ALT] nomines: les respostes SAML no van signades
    [ALT] domini-antic: les contrasenyes viatgen sense xifrar fins al domini
    [ALT] domini-antic: es connecta amb l'administrador del domini
    [MITJÀ] No guarda qui entra ni qui falla
    [MITJÀ] No guarda què canvien els administradors
    [MITJÀ] La sessió dura 720 hores
    [MITJÀ] Els tokens duren 60 minuts
    [MITJÀ] botiga: admet peticions des de qualsevol web
    [MITJÀ] domini-antic: Keycloak pot escriure al domini
    [BAIX] botiga: rep tots els rols de la persona
    [BAIX] nomines: no comprova la signatura de les peticions
    ```

## 4 · Arreglar-lo

Corregeix-ho per ordre. Després de cada canvi, torna a passar l'auditor. En una empresa no ho podries fer tot de cop: per a cada punt, escriu **a qui afecta** i si cal avisar.

Per exemple, posar una adreça de retorn exacta pot trencar una aplicació que ningú recordava. Primer es mira al registre qui la fa servir, i per saber-ho cal haver engegat els esdeveniments. Per això van dels primers,
encara que surtin com a «mitjà».

## 5 · Lliurament

Un informe de dues pàgines: resum per a la direcció sense paraules tècniques, taula de problemes amb gravetat i estat, i el que has deixat pendent i per què.

| Criteri | Pes |
| --- | --- |
| Troba els problemes i n'explica la conseqüència | 35 % |
| Els corregeix sense trencar res, i ho comprova | 35 % |
| L'ordre està raonat | 15 % |
| La direcció ho pot entendre | 15 % |

!!! tip "L'auditor no ho sap tot"
    Mira una llista de coses. No sap si l'aplicació dels tiquets deixa entrar tothom, ni si hi ha un compte de qui va marxar fa un any. «Cap avís» no vol dir «segur».
