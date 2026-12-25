# A3 · Ubuntu a FreeIPA

!!! abstract "En 1 minut"
    Ubuntu 26.04 pot ser **client** de FreeIPA, però no servidor. I hi ha un parany: les regles de `sudo` hi arriben i ningú les llegeix. És una bona pràctica de diagnosi.

!!! note "Què s'ha provat"
    No s'ha executat en aquest curs. Els problemes estan documentats a Launchpad i en un laboratori publicat. Comprova si ja s'han corregit.

## Unir-lo

```bash
sudo hostnamectl set-hostname ubu01.linux.empresa.lab
sudo apt install python3-packaging freeipa-client     # python3-packaging no s'instal·la sol, i fa falta
sudo ipa-client-install --mkhomedir
```

## El misteri

La Marta entra a `ubu01`. A `alma01`, `sudo systemctl restart httpd` li funciona. Aquí, `sudo` li diu que no té permís. Troba per què **abans** d'obrir la solució.

| Pregunta | Ordre |
| --- | --- |
| El servidor té la regla per a aquest equip? | `ipa sudorule-show reinicia-web` |
| L'equip coneix la Marta? | `id marta` |
| La regla d'accés la deixa? | `ipa hbactest --user=marta --host=ubu01.linux.empresa.lab --service=sudo` |
| `sudo` pregunta a SSSD? | `grep sudoers /etc/nsswitch.conf` |
| Quin `sudo` és? | `sudo --version` |

??? success "Solució"
    Ubuntu 26.04 fa servir **`sudo-rs`**, una versió nova escrita en Rust. És més segura en molts aspectes, però no llegeix les regles que vénen de SSSD. El `sudo` de sempre encara hi és:

    ```bash
    sudo /usr/bin/sudo.ws -l -U marta                      # ha de sortir la regla
    sudo update-alternatives --set sudo /usr/bin/sudo.ws
    ```

    A AlmaLinux 10 no passa: porta el `sudo` clàssic. Canonical vol deixar només `sudo-rs` més endavant, així que és una solució per a la 26.04 i no per sempre.

## La lliçó

Cap de les dues distribucions s'ha equivocat. Han pres decisions diferents, i **el problema és a la frontera**. Quan barregis sistemes, prova sempre el que hi ha entre l'un i l'altre: comptes, permisos, hora i noms.
