# Identitat segura

Una persona entra a l'empresa, hi treballa i un dia se'n va. Com li dones accés a tot amb **un sol compte**, i com l'hi treus **de veritat**? CFGS ASIX, perfil professional en
ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    Muntaràs el que hi ha a moltes empreses: un **Active Directory** amb Windows Server 2025 i un **Keycloak** sobre AlmaLinux 10, que és programari lliure. Després veuràs com fan el mateix
    **Microsoft Entra ID** i **Google Workspace**, i ho entendràs de seguida, perquè ja n'hauràs construït un.

## La sorpresa del curs

A les proves vam desactivar el compte de la Marta al domini, amb dues aplicacions obertes. Això és el que va passar:

| Moment | Entrar de nou | Intranet (OpenID Connect) | Tiquets (SAML) |
| --- | --- | --- | --- |
| Abans | Sí | Dins | Dins |
| Compte desactivat al domini | **No** | **Encara dins** | **Encara dins** |
| Sessions tancades a Keycloak | No | Fora | **Encara dins** |

Els tiquets continuarien oberts fins que caduqui la seva sessió, que està configurada a una hora. Desactivar un compte **no fa fora ningú**. El [lab 1](labs/lab1-baixa.md) t'ensenya a fer-ho bé.

## Primer, entendre-ho

Si no ets d'informàtica, o vols les idees abans que les ordres, comença per la [**Teoria**](teoria/index.md): sis pàgines que es llegeixen soles, amb exemples de cada dia i el detall tècnic en desplegables. Unes 5 hores.

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Entendre-ho | [L0 · Identitat](l00-identitat.md) | Distingir directori, entrada única i segon factor | 60 min |
| 2 · Construir-ho | [L1 · El domini](l01-domini.md) | Tenir persones, grups i certificats a Windows Server 2025 | 90 min |
| | [L2 · Keycloak](l02-keycloak.md) | Instal·lar-lo comprovat, xifrat i sense privilegis | 90 min |
| | [L3 · Connectar-los](l03-connecta.md) | Llegir el domini sense poder-lo tocar | 60 min |
| | [L4 · Una sola entrada](l04-sso.md) | Fer entrar dues aplicacions amb OpenID Connect i SAML | 2 h |
| | [L5 · Segon factor](l05-mfa.md) | Fer obligatori el codi i oferir passkeys | 60 min |
| | [L6 · Manteniment](l06-manteniment.md) | Copiar, recuperar i actualitzar | 60 min |
| 3 · Els grans | [L7 · Entra ID](l07-entra.md) | Entendre tenant, accés condicional i model híbrid | 2 h |
| | [L8 · Google](l08-google.md) | Què dona l'edició gratuïta d'un centre i què no | 60 min |
| | [L9 · Comparar](l09-comparar.md) | Triar amb criteri i no per la marca | 60 min |
| 4 · Laboratoris | [Labs 1 a 3](labs/lab1-baixa.md) | Una baixa completa, una revisió i una tria raonada | 5 h |
| 5 · Ampliació | [A1 a A3](ampliacio/a1-freeipa.md) | FreeIPA, Ubuntu amb Google, Ubuntu amb FreeIPA | 6 h |

Unes **18 hores** de curs i **6 més** d'ampliació. Curs curt, de 6 hores: L0, L3, L4, L5 i [lab 1](labs/lab1-baixa.md), amb les màquines ja preparades.

## Què necessites

| Màquina | Sistema | Memòria | Adreça |
| --- | --- | --- | --- |
| `dc01` | Windows Server 2025 (avaluació de 180 dies) | 4 GB | 10.10.10.10 |
| `sso01` | AlmaLinux 10 | 2 GB | 10.10.10.30 |
| `web01` | AlmaLinux 10 | 1 GB | 10.10.10.31 |
| Un client | Qualsevol navegador modern | — | La mateixa xarxa |

**No cal cap compte al núvol.** Entra ID i Google són teoria, amb demostració del docent si té un tenant.

## Versió de referència (desembre de 2026)

| Component | Versió | Suport |
| --- | --- | --- |
| **Keycloak** | 26.8.4 | Només l'última versió. **No n'hi ha cap LTS gratuïta** |
| Java | OpenJDK 21 | El porta AlmaLinux 10 |
| PostgreSQL | La d'AlmaLinux 10 | La porta AlmaLinux 10 |
| AlmaLinux | 10 | Fins al 2035 |
| Windows Server | 2025 | Suport ampliat fins al 2034 |

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Microsoft Entra, Active Directory, Google
    Workspace i Keycloak són marques dels seus propietaris; aquest curs no hi té cap relació.
