# NixOS-KodNovaOS
"Personal NixOS ecosystem featuring Flakes, Ephemeral Root (Impermanence), and custom Nix modules. A fully reproducible, multi-host configuration for workstations and servers."

## The Dendritic Pattern
Structured around [the Dendritic Pattern](https://github.com/mightyiam/dendritic)

A modular approach where each host is built by composing standalone modules.

Adding a new machine is as simple as declaring what it should be. [example](https://github.com/KodNova/NixOS-KodNovaOS/blob/main/modules/fleet.nix)

## Deploy
See [Installation Docs](https://github.com/KodNova/NixOS-KodNovaOS/blob/main/Docs/Installation.md)

## Host
- Sol (desktop) ✅
- Luna (Laptop) ✅
- Zpm (server) 🚧
- Kino (HTPC) 🚧

## Modules
- Workstation ✅
- Gaming ✅
- Homelab Server 🚧
- HTPC 🚧

## Users
Each person has a module in `modules/users/`. Add one or more to a machine in
`modules/fleet.nix`.



## Secrets
Managed with [sops-nix](https://github.com/Mic92/sops-nix). Secrets are committed encrypted and each host decrypts them at boot with its own SSH host key. See [Secrets Docs](https://github.com/KodNova/NixOS-KodNovaOS/blob/main/Docs/Secrets.md)
- Sol ✅
- Luna ✅
- Zpm 🚧
