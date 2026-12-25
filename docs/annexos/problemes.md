# B · Resolució de problemes

Segueix sempre el mateix ordre: **nom, hora, certificat, compte, permís**. Nou de cada deu problemes són als tres primers.

```bash
getent hosts dc01.empresa.lab sso.empresa.lab intranet.empresa.lab     # nom
timedatectl | grep synchronized                                        # hora
openssl s_client -connect dc01.empresa.lab:636 -CAfile empresa-ca.crt </dev/null | grep Verif    # certificat
```

| Símptoma | Mira |
| --- | --- |
| Ningú no pot entrar | `systemctl status keycloak postgresql`, i si `dc01` respon al 636 |
| Una sola persona no pot | *Events*: `user_disabled`, `user_temporarily_disabled` o `invalid_user_credentials` |
| Els codis del mòbil fallen a tothom | L'hora de `sso01` |
| El codi falla a una persona | L'hora del seu mòbil, o ha fet servir el mateix codi dues vegades |
| Entra, però l'aplicació diu 403 | El grup al domini, i un minut d'espera |
| Ha funcionat fins avui | Un certificat caducat: `openssl x509 -enddate -noout -in …` |
| Una baixa no fa fora de la intranet | `sso01` ha d'arribar a `intranet.empresa.lab:443`. Si `sso01` surt per un proxy, hi ha d'haver una excepció per a `.empresa.lab` |
| `05-baixa.sh` diu que no coneix la persona | L'has moguda de carpeta massa aviat ([lab 1](../labs/lab1-baixa.md)) |

La fila del proxy ens va passar a nosaltres: el guió deia que tot anava bé i la Marta continuava dins. **Comprova sempre des de l'altra banda.**
