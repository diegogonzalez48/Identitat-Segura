# Lab 3 · Tria per a tres clients

!!! abstract "En 1 minut"
    Tres clients inventats, tres respostes diferents. No hi ha una solució única: es valora el **raonament**. Temps: 1 hora, en grups de tres.

## Els clients

=== "Escola Can Roure"
    450 alumnes de 3 a 16 anys i 40 docents. Tenen Google Workspace for Education Fundamentals. Una aula amb 25 Ubuntu. Una persona porta la informàtica 4 hores a la setmana.

=== "Metalls Besòs SL"
    85 persones, 60 amb Windows. Paguen Microsoft 365 Business Premium. Un Windows Server al taller amb el programa de les màquines, que ha de funcionar encara que caigui internet. L'any passat els van robar un compte de correu.

=== "Ajuntament de Vallfosca"
    120 persones. Vuit aplicacions web pròpies, cadascuna amb la seva contrasenya. El ple ha aprovat prioritzar programari lliure i dades a la Unió Europea. Dues persones d'informàtica.

## Què heu de fer

Per a cada client, mitja pàgina:

1. **On són les persones** (la font única) i **per on s'entra**.
2. Què es fa la primera setmana, amb el que ja tenen.
3. Què **no** li recomaneu, i per què.
4. Què passa si cau internet, i si marxa qui ho porta.

??? success "Una orientació, no la solució"
    - **Can Roure**: Google ja és el directori. Segon factor per a docents, control d'aplicacions i res més. Un Keycloak amb 4 hores a la setmana seria un risc. Per als Ubuntu, l'[ampliació A2](../ampliacio/a2-google-ubuntu.md).
    - **Metalls Besòs**: Business Premium inclou Entra ID P1, així que l'accés condicional **ja el paguen**. Híbrid amb sincronització del hash, i el domini local per al taller.
    - **Vallfosca**: AD o el directori que tinguin, i Keycloak davant de les vuit aplicacions. Dues persones ho poden portar si hi ha còpies provades i algú que les substitueixi.

## Defensa

Tres minuts per grup. La resta fa de client i pregunta: **quant costa, qui ho manté i què passa si us equivoqueu**.
