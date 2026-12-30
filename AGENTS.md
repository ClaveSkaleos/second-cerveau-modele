# Second cerveau de [À REMPLIR : prénom] : point d'entrée de tout agent

**Avant tout : si `global/moi.md` contient encore « À REMPLIR », ce cerveau n'est pas configuré. Lis `DEMARRAGE.md` en entier et suis-le avant toute autre tâche.**

Ce fichier dit où est chaque chose et quoi lire selon la tâche. `CLAUDE.md` ne fait que renvoyer ici : n'y écris rien.

## La personne en bref
- Activité : [À REMPLIR : activité en une phrase]
- Le reste (offre, clients, outils, façon de travailler) : `global/moi.md`.
- Règles de travail et interdits : `global/AGENTS.md`.

## Sommaire : par où entrer
Lis seulement ce qui sert à la tâche. Si l'information n'existe pas, dis-le, ne devine pas, et propose de la créer.

| Si on parle de… | Entrée |
|---|---|
| un client ou un projet nommé | la carte des projets ci-dessous |
| qui est la personne, son offre, sa cible | `global/moi.md` |
| écrire en son nom (message, post, e-mail, page) | `global/ton.md` |
| ce qu'elle aime ou refuse (visuel, livrables, présentation) | `global/gouts.md` |
| une correction déjà faite | `global/lecons.md` |
| une tâche qui se répète | `skills/README.md` |

## Carte des projets
| Projet | Dossier | Statut |
|---|---|---|

Garde cette carte à jour à chaque création, pause ou archivage de projet.

## Rangement
- `global/` : ce qui vaut partout (qui elle est, son ton, ses goûts, ses règles, ses leçons).
- `projects/` : un dossier par projet, en minuscules avec des tirets. Donne-lui le nom du dossier de travail sur l'ordinateur : c'est ainsi que la fiche est retrouvée toute seule.
- `skills/` : les savoir-faire répétables.
- `notes/` : `journal/AAAA-MM-JJ.md`, `idees/`, et `a-valider.md` (règles générales proposées, pas encore acceptées).
- `archives/` : projets finis. À ne lire que pour un besoin précis.
- `modeles/` : modèles de fiches à copier.
- `bin/`, `hooks/`, `curator/`, `install.sh` : la mécanique. N'y touche pas sans demande.
- `.tmp/` : brouillons, jamais enregistrés.

## Un projet
- `About.md` obligatoire, copié de `modeles/About.md`, 8 Ko au plus. Lis ses décisions avant de proposer un changement.
- `Roadmap.md` seulement s'il y a de vraies tâches ouvertes.
- Statuts : `active`, `paused`, `done`. Un projet `done` part dans `archives/`.

## Où ranger quoi
| Ce que tu as appris | Où ça va |
|---|---|
| Décision validée (raison et date) | `## Decisions` de l'`About.md` du projet |
| Où en est le projet | `## Current state` de son `About.md` |
| Règle propre à un projet | `## Règles de travail` de son `About.md` |
| Erreur et sa résolution | `Solutions.md` dans le dossier du projet |
| Règle qui vaut partout | `notes/a-valider.md`, puis `global/lecons.md` après accord |
| Goût ou ton | `notes/a-valider.md`, puis `global/gouts.md` ou `global/ton.md` après accord |
| Méthode à refaire souvent | un skill dans `skills/`, après accord |
| Idée pas encore décidée | `notes/idees/` |
| Ce qui s'est passé aujourd'hui | `notes/journal/AAAA-MM-JJ.md`, 1 à 3 lignes par projet |

## Garder le cerveau efficace
- Une information, un seul endroit : modifie le fichier existant au lieu d'en créer un.
- Le plus petit niveau d'abord : une ligne dans la bonne section, pas un fichier pour trois lignes.
- Tailles limites, contrôlées par `bin/brain-budget.sh` : au-dessus, résume et archive l'historique, sans perdre les règles ni les décisions.
- Jamais de secret (clé, mot de passe, code), ni de vidéo ou gros fichier.
- Supprimer = archiver.

## Commandes
- « charge le projet X » · « nouveau projet : … » · « enregistre » · « range le cerveau » : voir `skills/brain/SKILL.md`.
