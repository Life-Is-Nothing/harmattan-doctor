# HARMATTAN Doctor

Script de **diagnostic** pour la suite HARMATTAN : ports des services, outils PATH, disque, présence des projets.

## Usage

```bash
chmod +x doctor.sh
./doctor.sh
```

## Vérifie

| Check | Détail |
|-------|--------|
| Services | Hub 8077, Network 8088, PT 8090, Sahel 8099, Cortex 8100 |
| Outils | nmap, nuclei, subfinder, httpx, ffuf, … |
| Disque | espace home |
| Projets | dossiers locaux attendus |

## Éthique

Outil d’ops lab uniquement — ne scanne pas de cibles distantes.

## Suite

Index : [harmattan-suite](https://github.com/Life-Is-Nothing/harmattan-suite)
