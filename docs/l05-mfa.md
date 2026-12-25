# L5 · Segon factor i passkeys

!!! abstract "En 1 minut"
    Una contrasenya es pot endevinar, comprar o demanar per correu. Un segon factor atura gairebé tot això. Però no tots són iguals: un **codi** es pot dictar a una web falsa, i una **passkey**, no.

## Quin segon factor

| Factor | Atura contrasenyes robades | Resisteix una web falsa | Pega |
| --- | --- | --- | --- |
| SMS | Sí | No | Es pot desviar el número. Evita'l |
| Codi al mòbil (TOTP) | Sí | **No** | Depèn de l'hora |
| Avís al mòbil | Sí | No | La gent accepta per cansament. Cal que demani un número |
| **Passkey** o clau FIDO2 | Sí | **Sí** | Cal pensar què passa si es perd |

La passkey resisteix perquè el navegador només l'ofereix al **domini on es va crear**. A `sso-empresa.example` no surt, encara que la pàgina sigui idèntica.

## Fer-lo obligatori

El flux que porta Keycloak demana el codi **només a qui ja l'ha activat**. Qui no l'ha activat, entra amb la contrasenya i prou. El guió copia el flux i ho arregla:

```bash
./04-mfa.sh
```

```text
navegador-empresa forms: ALTERNATIVE
  Username Password Form: REQUIRED
  navegador-empresa Browser - Conditional 2FA: CONDITIONAL
    Condition - user configured: DISABLED      ← aquest era el forat
    Condition - credential: REQUIRED           ← si entres amb passkey, no cal codi
    OTP Form: REQUIRED
```

La propera vegada que la Marta entri, li demanarà que l'activi:

![Activar el segon factor](assets/captures/activa-codi.png){ width="480" }

!!! warning "El primer que arriba, guanya"
    Si algú roba una contrasenya **abans** que la persona activi el segon factor, l'activarà ell. El dia de l'alta, fes-ho amb la persona al davant.

## Una passkey

A `https://sso.empresa.lab:8443/realms/empresa/account/`, *Seguretat del compte ‣ Identificació*, a la secció sense contrasenya. La pantalla d'entrada ja l'ofereix:

![L'entrada, amb l'opció de clau de seguretat](assets/captures/entrada.png){ width="520" }

Funciona amb Windows Hello, el mòbil o una clau USB. Cal que el navegador confiï en el certificat: amb un avís de certificat, les passkeys **no funcionen**.

## Quan es perd el mòbil

| Pas | Què fas |
| --- | --- |
| 1 | Comproves qui és **per un altre camí**: en persona, o trucant tu al número que ja tenies |
| 2 | *Users ‣ la persona ‣ Credentials*: esborres el codi o la passkey perduda |
| 3 | *Sessions*: tanques totes les sessions |
| 4 | Entra i en configura un de nou, amb tu al davant |

El punt 1 és el feble. Trucar fent-se passar per algú que ha perdut el mòbil és un engany molt habitual.

??? question "Comprova què has après"
    1. La Marta escriu contrasenya i codi en una web falsa. Què ha guanyat l'atacant? I amb una passkey?
    2. Per què qui entra amb passkey no ha de posar també el codi?

    ??? success "Solució"
        1. Amb el codi, pot entrar si el fa servir de seguida. Amb la passkey, res: el navegador no l'ofereix en un altre domini.
        2. Ja són dos factors: el dispositiu que té i l'empremta o el PIN que hi posa.
