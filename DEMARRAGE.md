# Démarrage : guide pour l'agent

Tu es l'agent (Claude Code ou autre) chargé d'installer ce second cerveau **pour la personne qui te parle** et de l'adapter à son métier. Ce guide se suffit à lui-même : suis les étapes dans l'ordre. Chacune finit par une preuve ; ne passe pas à la suivante sans elle.

**Le résultat attendu** : son propre dépôt privé, relié à son ordinateur, rempli avec ses mots, avec au moins un vrai projet, et tous les contrôles au vert.

## Ta façon de faire
- Elle ne code sans doute pas. Lance toi-même les commandes, dis en une phrase simple ce que tu fais.
- Une seule question à la fois, avec un exemple ou ta recommandation. « Je ne sais pas » ou « plus tard » est une réponse valable.
- Ce guide la tutoie. Adapte-toi : si ses réglages ou ses messages montrent qu'elle préfère le vouvoiement, vouvoie-la.
- N'invente rien sur elle ni sur son activité. Une déduction se fait confirmer.
- Demande son accord avant de créer un dépôt, d'installer un logiciel ou de modifier `~/.claude`.
- Jamais de mot de passe, de clé ni de code dans la conversation ou dans une fiche. Pour une connexion, c'est elle qui tape.
- **Reprise** : si le démarrage a été interrompu, lance `bash ~/brain/bin/brain-check.sh`. Il dit ce qui manque ; reprends à cette étape sans reposer les questions déjà répondues. Si ce fichier n'existe pas, reprends à l'étape 1.

## Étape 1 : son propre dépôt privé
Ses notes vont y être envoyées. Elles ne doivent jamais partir vers le dépôt modèle.

1. Vérifie `git --version`, `python3 --version` (3.8 ou plus), `gh --version`. Il manque Git ou Python sur Mac : `xcode-select --install`. Il manque `gh` : https://cli.github.com (sur Mac avec Homebrew : `brew install gh`). Sur Windows, tout se fait dans WSL.
2. `gh auth status`. Pas connectée : elle lance elle-même `gh auth login`, choisit GitHub.com, HTTPS, puis le navigateur. Ensuite : `gh auth setup-git`.
3. Regarde si `~/brain` existe déjà. Si c'est autre chose que ce cerveau, montre-lui ce que c'est et propose de le renommer (`mv ~/brain ~/brain-ancien`). Sans son accord, arrête-toi là : tous les scripts passent par `~/brain`.
4. Propose un nom de dépôt (`second-cerveau`), demande l'accord, puis selon le cas :

| Situation | Commandes |
|---|---|
| Tu as seulement le lien du modèle | `gh repo create second-cerveau --template <propriétaire/modèle> --private`, attends 5 secondes, puis `gh repo clone second-cerveau ~/brain` |
| Le modèle a déjà été cloné ici (`git remote -v` montre le modèle) | dans ce dossier : `git remote remove origin`, puis `gh repo create second-cerveau --private --source . --push` |
| Dossier reçu en ZIP, sans `.git` | dans ce dossier : `git init -b main && git add -A && git commit -m "Départ"`, puis `gh repo create second-cerveau --private --source . --push` |
| Elle a déjà créé son dépôt avec « Use this template » | `gh repo clone <son-compte>/<son-dépôt> ~/brain` |

Le clone est vide ? GitHub n'a pas fini la copie : attends 10 secondes et fais `git -C ~/brain pull`.
Ces commandes mettent le cerveau dans `~/brain` ; il pourra être déplacé à l'étape 2.
Elle ne veut pas de dépôt en ligne : c'est possible, tout reste sur l'ordinateur. Fais alors `git remote remove origin` et préviens-la qu'il n'y aura pas de sauvegarde ailleurs.

**Preuve** : `bash <dossier du cerveau>/bin/brain-depot.sh` répond « vérifié ». S'il répond « REFUSÉ », règle la cause, ne la contourne jamais.

## Étape 2 : brancher à son ordinateur
1. Demande, une à la fois : son prénom ; son activité en une phrase (ses mots suffisent, par exemple « Fleuriste à Lyon ») ; où ranger le cerveau (recommande `~/brain` ; déconseille un dossier synchronisé par iCloud, Dropbox ou OneDrive) ; si elle veut la relecture de fin de session (recommande oui : après chaque session de travail, Claude range seul les décisions et corrections ; cela utilise un peu de son forfait Claude ; elle peut changer d'avis). **Exception** : si elle manipule des informations de santé, de justice ou d'autres données confidentielles sur des personnes, recommande **non** : cette relecture écrit et envoie sans contrôle humain, et aucun script ne sait reconnaître un nom.
2. Elle a déjà un `~/.claude/CLAUDE.md` : lis-le, et signale toute règle qui contredit `global/AGENTS.md`. C'est elle qui choisit laquelle garder.
3. Montre ce qui va changer, sans rien toucher : `bash <dossier du cerveau>/install.sh --simuler --nom "…" --activite "…" --fin-session oui`, avec `--dossier "…"` si elle a choisi un autre endroit.
4. Lis-lui la liste en mots simples et demande l'accord. Ses fichiers existants sont copiés dans `~/.brain-backup/` et complétés, jamais remplacés.
5. Relance la même commande avec `--oui` à la place de `--simuler`.

Le script s'arrête avec « ARRÊT » : lis la raison, règle-la avec elle. Ne modifie pas ses fichiers à la main pour passer outre.

**Preuve** : `bash ~/brain/bin/brain-save.sh "installation"`, puis `bash ~/brain/bin/brain-check.sh`. Les points 1 à 5 et 8 sont OK. Le 6 se règle à l'étape 3, le 7 à l'étape 4.

## Étape 3 : apprendre à la connaître
Chaque champ à remplir est marqué `[À REMPLIR : …]`. Liste-les : `grep -rnF "[À REMPLIR" ~/brain/AGENTS.md ~/brain/global`.

Si elle a un site, une page LinkedIn ou une présentation, demande le lien ou le fichier d'abord : lis-le, propose tes réponses, elle corrige. C'est plus rapide pour elle.

Pose ces questions une par une, dans cet ordre, sans en grouper deux. Saute celles dont tu as déjà la réponse. Après chaque réponse, écris tout de suite dans le fichier, avec ses mots :

| Question | Fichier |
|---|---|
| Qui sont tes clients, et quel problème tu leur règles ? | `global/moi.md` |
| Comment ils te trouvent ? | `global/moi.md` |
| Qu'est-ce que tu vends, et comment ça se passe de la demande à la livraison ? | `global/moi.md` |
| Tu travailles seul ou avec qui ? | `global/moi.md` |
| Quels logiciels tu ouvres chaque semaine ? | `global/moi.md` |
| Ton objectif des 3 prochains mois ? | `global/moi.md` |
| Qu'est-ce qui te prend trop de temps ? | `global/moi.md` |
| Tu es à l'aise avec la technique ? Qu'est-ce que je peux décider seul ? (langue de réponse : celle qu'elle emploie, fais juste confirmer) | `global/AGENTS.md` |
| Dans ton métier, qu'est-ce que je ne dois jamais faire sans ton accord ? | `global/AGENTS.md` |
| Tu tutoies ou vouvoies tes clients ? | `global/ton.md` |
| Tu publies quelque part (réseaux, site) ? Sur quel ton ? | `global/ton.md` |
| Colle-moi 1 à 3 vrais messages ou posts que tu as écrits. | `global/ton.md` |
| Quels mots ou tournures tu ne supportes pas ? | `global/ton.md` |

Pour le ton : tire toi-même 3 à 5 traits de ses textes, montre-les, fais corriger. Retire des exemples les noms et données de clients.
Pas de réponse : écris « pas concerné » ou « à voir plus tard » à la place du champ. Aucun `[À REMPLIR` ne doit rester.
Ne remplis pas `global/gouts.md` par des questions : il se remplit avec ses vrais retours. Note seulement ce qu'elle vient de dire.

**Preuve** : le point 6 de `brain-check.sh` est OK. Montre-lui un résumé de 6 lignes et demande « c'est bien toi ? ».

## Étape 4 : adapter à son métier
La structure de base reste la même pour tout le monde : c'est ce qui permet aux scripts de marcher. Ce qui change, ce sont les projets, les règles et les skills.

1. **Choisir ce qu'est un « projet » pour elle.** Propose, elle tranche :

| Son activité ressemble à… | Un projet = | Projets de départ possibles |
|---|---|---|
| Prestations (conseil, agence, freelance, artisan) | un client ou un chantier | `prospection`, `clients/<nom>` |
| Formation, coaching | un programme ou un groupe | `<programme>`, `contenu` |
| Commerce, restaurant, boutique en ligne | un domaine de l'activité | `ventes`, `fournisseurs`, `communication` |
| Logiciel, produit | le produit, puis chaque gros chantier | `<produit>`, `support` |
| Création, média | une série ou un canal | `<canal>`, `partenariats` |
| Profession réglementée (santé, droit, comptabilité) | un domaine interne, **jamais un patient ni un dossier nominatif** | `cabinet`, `modeles-de-documents` |
| Salarié, usage personnel | un dossier en cours | les 2 ou 3 sujets du moment |

2. **Créer 1 à 3 vrais projets**, pas plus, avec elle : ceux sur lesquels elle travaille cette semaine. Copie `modeles/About.md` dans `projects/<nom>/`, remplis-le avec ses réponses, ajoute la ligne à la « Carte des projets » d'`AGENTS.md`. Donne au dossier le nom de son dossier de travail sur l'ordinateur, en minuscules, sans accents, avec des tirets (« Ateliers entreprise » devient `ateliers-entreprise`) : la fiche se chargera toute seule quand elle y ouvrira Claude. Pas de dossier de travail : choisis un nom simple, il servira le jour où elle en créera un. Ne crée pas de dossier vide « au cas où ».
3. **Compléter le sommaire** d'`AGENTS.md` : une ligne seulement pour un sujet fréquent que ni le sommaire ni la carte des projets ne couvrent déjà.
4. **Compléter les règles de son métier.** Ses interdits sont déjà notés à l'étape 3. Demande seulement s'il y a des mentions obligatoires, un vocabulaire ou des validations à respecter, et écris-les, courtes, dans `global/AGENTS.md`. Si elle développe des logiciels, crée `global/technique.md` avec ses outils et ses règles de mise en ligne, et ajoute sa ligne au sommaire.
5. **Repérer les tâches répétées.** Propose 1 à 3 skills en une ligne chacun (par exemple : devis, compte rendu de rendez-vous, publication). N'en crée un que si elle a déjà fait cette tâche au moins deux fois et qu'elle dit oui, en suivant `skills/README.md`. Note les autres dans `notes/idees/skills-possibles.md`.

**Preuve** : chaque ligne de la carte mène à un `About.md` rempli.

## Étape 5 : prouver que ça marche
Fais les quatre essais, avec ses vraies données :
1. Écris une ligne dans `notes/journal/<date du jour>.md` : le démarrage est fait, et avec quels projets.
2. `bash ~/brain/bin/brain-save.sh "démarrage : cerveau rempli"` répond « enregistré et envoyé ».
3. `bash ~/brain/bin/brain-chercher.sh "<une question sur son activité>"` trouve la bonne fiche.
4. `bash ~/brain/bin/brain-check.sh` finit par « Tout est en place. »

Un essai échoue : trouve la cause et corrige avant de conclure.

## Étape 6 : passer la main
Dis-lui, en quelques lignes :
- ce qui est installé, le lien de son dépôt, où sont les sauvegardes de ses anciens réglages ;
- de fermer cette session et d'en ouvrir une nouvelle, puis de demander « c'est quoi mes projets ? » : c'est l'essai final, qu'elle seule peut faire ;
- les phrases utiles : « charge le projet X », « nouveau projet : … », « enregistre », « range le cerveau » ;
- que rien de général n'entre dans le cerveau sans son accord, et qu'on n'y met jamais de mot de passe.

## Si elle utilise autre chose que Claude Code
- **Codex** : seulement si `~/.codex/AGENTS.md` n'existe pas, `ln -s ~/brain/global/AGENTS.md ~/.codex/AGENTS.md`. S'il existe, propose d'y ajouter une ligne qui demande de lire `~/brain/global/AGENTS.md`. Pas de lecture automatique ni de relecture de fin de session.
- **Claude dans le cloud ou autre agent** : la règle à coller dans le projet est « Clone mon dépôt second-cerveau, lis `AGENTS.md` et `global/AGENTS.md`, puis la fiche du projet ».
- **Deuxième ordinateur** : `gh repo clone second-cerveau ~/brain`, puis `bash ~/brain/install.sh`. Les fiches sont déjà remplies.
