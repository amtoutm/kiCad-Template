# KiCad-Template

Template de dépôt pour projets électroniques KiCad (hardware + firmware + mécanique).

## Structure

```
KiCad-Template/
│
├── .github/
│   └── workflows/
│       └── kibot.yml     # CI : génère les fichiers de fabrication à chaque push
│
├── hardware/
│   ├── project.kicad_pro
│   ├── project.kicad_sch
│   ├── project.kicad_pcb
│   ├── kibot.yaml        # Configuration KiBot (PDF, gerbers, BOM, pick & place, ERC/DRC)
│   │
│   ├── sym-lib-table     # Déclare la bibliothèque de symboles locale du projet
│   ├── fp-lib-table      # Déclare la bibliothèque d'empreintes locale du projet
│   │
│   ├── symbols/          # Bibliothèques de symboles personnalisés
│   │   └── project_symbols.kicad_sym
│   ├── footprints/       # Bibliothèques d'empreintes personnalisées
│   │   └── project_footprints.pretty/
│   ├── 3dmodels/         # Modèles 3D (.step, .wrl)
│   │
│   ├── fabrication/      # Générés par KiBot (ignorés par git, voir section dédiée)
│   │   ├── gerbers/      # Fichiers Gerber + perçage + zip pour fabrication PCB
│   │   ├── bom/          # Nomenclature (BOM CSV)
│   │   ├── pick_place/   # Fichiers de placement (CPL)
│   │   ├── pdf/          # Exports PDF (schéma, assemblage)
│   │   └── reports/      # Rapports ERC/DRC
│   │
│   └── outputs/          # Autres exports (netlists, etc.)
│
├── docs/
│   ├── datasheets/       # Datasheets des composants
│   ├── images/           # Captures d'écran, photos, rendus
│   └── notes.md          # Notes de conception
│
├── firmware/             # Code embarqué associé à la carte
│
├── mechanical/           # Fichiers mécaniques (boîtier, STEP, DXF)
│
├── scripts/              # Scripts d'automatisation (export, BOM, CI...)
│
├── README.md
├── LICENSE
└── .gitignore
```

## Utilisation

1. Copier ce template pour démarrer un nouveau projet.
2. Renommer les fichiers projet et les bibliothèques locales avec :
   ```
   scripts/rename_project.sh MonProjet
   ```
   Ceci renomme `hardware/project.kicad_pro/.kicad_sch/.kicad_pcb`, les bibliothèques
   locales `project_symbols.kicad_sym` / `project_footprints.pretty`, et met à jour
   les références dans `sym-lib-table`, `fp-lib-table` et le `.kicad_pro`.
3. Copier [`docs/README_template.md`](docs/README_template.md) à la racine en tant que
   `README.md` du projet, puis le compléter (description, schéma, PCB, BOM...).
4. Compléter `docs/notes.md` au fil de la conception.
5. Placer les datasheets des composants utilisés dans `docs/datasheets/`.

## Bibliothèques locales

`hardware/sym-lib-table` et `hardware/fp-lib-table` déclarent une bibliothèque de
symboles (`symbols/project_symbols.kicad_sym`) et une bibliothèque d'empreintes
(`footprints/project_footprints.pretty/`) propres au projet, référencées via la
variable KiCad `${KIPRJDIR}`. Ajoute-y tes symboles/empreintes personnalisés au fil
du projet — KiCad les détectera automatiquement à l'ouverture de `hardware/*.kicad_pro`.

## Génération des fichiers de fabrication (KiBot)

[KiBot](https://kibot.readthedocs.io/) automatise la génération des livrables à partir du
projet KiCad, selon la configuration [`hardware/kibot.yaml`](hardware/kibot.yaml) :

- PDF du schéma (`fabrication/pdf/schematic.pdf`)
- PDF d'assemblage PCB, face avant et arrière (`fabrication/pdf/assembly.pdf`)
- Gerbers + fichier de perçage, avec une archive zip prête à envoyer au fabricant
  (`fabrication/gerbers/`)
- BOM au format CSV (`fabrication/bom/bom.csv`)
- Fichier de placement CMS / pick & place (`fabrication/pick_place/`)
- Vérifications ERC/DRC automatiques avant toute génération (rapports dans
  `fabrication/reports/`) — si le schéma ou le PCB contient une erreur, KiBot
  s'arrête et ne produit aucun fichier de fabrication.

Tous ces dossiers sont regénérables et ignorés par git (voir `.gitignore`) : seul
`hardware/kibot.yaml` est versionné.

### Option 1 — Génération locale

Pour un projet confidentiel, ou simplement pour vérifier les fichiers avant de
pousser sur un dépôt distant, génère tout en local, rien ne sort de la machine :

```bash
cd hardware
kibot -c kibot.yaml
```

Utilise `kibot -c kibot.yaml --list` pour lister les cibles disponibles, ou
`kibot -c kibot.yaml <nom_de_cible>` pour n'en générer qu'une seule (ex. `gerbers`,
`bom`).

### Option 2 — Génération automatique via CI (GitHub Actions)

Le workflow [`.github/workflows/kibot.yml`](.github/workflows/kibot.yml) exécute
KiBot automatiquement dès que les fichiers du dossier `hardware/` changent :

```
git push
   ↓
GitHub Actions se déclenche
   ↓
KiBot tourne dans le conteneur officiel INTI-CMNB/KiBot
   ↓
Artifacts générés (PDF, gerbers, BOM, pick & place...)
   ↓
Téléchargeables depuis l'onglet "Actions" du dépôt GitHub
```

Aucune installation n'est nécessaire côté CI : l'action utilise une image Docker
qui embarque déjà KiCad et KiBot. Les fichiers générés sont attachés au run sous
forme d'artifact téléchargeable (conservés un certain temps par GitHub, pas commités
dans le dépôt).

**Confidentialité — quand ne pas utiliser cette CI :** les artifacts GitHub Actions
sont stockés sur l'infrastructure de GitHub, y compris pour un dépôt privé. Si le
projet doit rester strictement local (design sous NDA, brevet en cours, etc.) :

- n'ajoute pas de remote GitHub (`git` reste utilisable uniquement en local, ou
  vers un serveur git auto-hébergé de confiance), ou
- supprime/désactive `.github/workflows/kibot.yml` (renomme-le en `.yml.disabled`
  ou supprime-le), et
- utilise uniquement l'Option 1 (génération locale) pour produire les fichiers
  de fabrication.

## Licence

Voir [LICENSE](LICENSE) — aucune licence n'a encore été choisie pour ce template.
