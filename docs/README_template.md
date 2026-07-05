# [Nom du projet]

> Copier ce fichier vers la racine du dépôt en tant que `README.md` une fois le
> projet renommé (`scripts/rename_project.sh`), puis compléter chaque section.

## Description du projet

Brève présentation de la carte : à quoi elle sert, dans quel système elle
s'intègre, contraintes principales (alimentation, taille, environnement...).

## Objectifs

- [ ] Objectif fonctionnel 1
- [ ] Objectif fonctionnel 2
- [ ] Contrainte (coût, consommation, dimensions, certification...)

## Schéma

Vue d'ensemble de l'architecture électronique (blocs fonctionnels, choix de
composants clés).

| | |
|---|---|
| Fichier source | [`hardware/[nom].kicad_sch`](../hardware/) |
| Export PDF | [`hardware/fabrication/pdf/`](../hardware/fabrication/pdf/) |

![Schéma](images/schematic.png)

## PCB

Description du routage : nombre de couches, stack-up, dimensions, points
d'attention (impédance contrôlée, plans de masse, découplage...).

| | |
|---|---|
| Fichier source | [`hardware/[nom].kicad_pcb`](../hardware/) |
| Dimensions | `L x l mm`, `N` couches |
| Gerbers | [`hardware/fabrication/gerbers/`](../hardware/fabrication/gerbers/) |
| Pick & Place | [`hardware/fabrication/pick_place/`](../hardware/fabrication/pick_place/) |

![PCB - dessus](images/pcb_top.png)
![PCB - dessous](images/pcb_bottom.png)

## BOM

| | |
|---|---|
| Fichier | [`hardware/fabrication/bom/`](../hardware/fabrication/bom/) |
| Fournisseur(s) visé(s) | DigiKey / Mouser / LCSC / JLCPCB / PCBWay |
| Coût unitaire estimé | — |

Composants critiques ou à approvisionner en priorité (rupture de stock,
délai long, alternative connue) :

- ...

## Historique des versions

| Version | Date | Auteur | Changements |
|---|---|---|---|
| v0.1 | AAAA-MM-JJ | — | Version initiale |

## Licence

Voir [`LICENSE`](../LICENSE).
