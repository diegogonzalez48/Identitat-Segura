# Identitat segura

**🌐 Web: <https://diegogonzalez48.github.io/Identitat-Segura/>**

Un sol compte per a tot, i com treure'l **de veritat**: Active Directory, Keycloak sobre AlmaLinux 10, Microsoft Entra ID i Google Workspace. CFGS ASIX, perfil professional en ciberseguretat (material de suport per
a 0374, 0378, C037, C038 i 0379).

| Part | Contingut |
| --- | --- |
| [Teoria T1–T6](docs/teoria/index.md) | Què és, per a què serveix i què aporta, sense muntar res i per a dos nivells |
| [L0–L6](docs/l00-identitat.md) | Domini, Keycloak, entrada única amb OIDC i SAML, segon factor, passkeys, còpies |
| [L7–L9](docs/l07-entra.md) | Entra ID i Google (teoria), comparar i triar |
| [Labs 1–3](docs/labs/lab1-baixa.md) | Una baixa completa, el regne heretat, tria per a tres clients |
| [A1–A3](docs/ampliacio/a1-freeipa.md) | FreeIPA, Ubuntu amb Google, Ubuntu a FreeIPA |

## Els guions

| Carpeta | Què fa |
| --- | --- |
| `exemples/windows` | Domini, persones, certificats i baixa, a Windows Server 2025 |
| `exemples/keycloak` | Instal·lació, regne, connexió amb el domini, aplicacions, segon factor, baixa i còpia xifrada |
| `exemples/web` | Apache amb OpenID Connect i SAML |
| `exemples/auditor` | Revisa l'exportació d'un regne, sense connectar-se enlloc |

`exemples/lab2-heretat/heretat.json` és **insegur a propòsit**: només per al laboratori.

## Proves

```bash
sudo proves/prova.sh      # cal Docker
```

**Provat el 25/12/2026** a GitHub amb AlmaLinux 10 (contenidors amb systemd) i Keycloak 26.8.4: instal·lació, connexió per LDAPS, qui entra a cada aplicació, segon factor obligatori, baixa amb sessions obertes, auditor, i
còpia xifrada i restaurada. Les passkeys i les captures, amb Chrome en un Ubuntu 24.04.

**No provat:** cap **Windows Server** (el domini de les proves és un Samba, i els guions de PowerShell només s'han analitzat), els certificats fets amb AD CS, SELinux i `firewalld` (no hi són als contenidors), Entra ID, Google Workspace i les
tres ampliacions.

## Web i manteniment

Es genera amb [Zensical](https://zensical.org/) i es publica a GitHub Pages amb cada `push` a `main` (Settings → Pages → Source: GitHub Actions).

| Component | Versió | Fi de suport |
| --- | --- | --- |
| Keycloak | 26.8.4, a `exemples/keycloak/installa.sh` | Quan surt la següent. **Actualització manual**: versió i empremta |
| AlmaLinux | 10 | 2035 |
| Zensical | 0.1.5 (beta, MIT) | — |

- `exemples.yml`: tota la prova, quan canvien els guions i l'1 de cada mes. `auditoria.yml`: `pip-audit`, ShellCheck, PSScriptAnalyzer i enllaços. Dependabot, cada dilluns.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
