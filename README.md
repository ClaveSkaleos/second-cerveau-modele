# Mon second cerveau

Un dossier de fichiers texte que Claude lit et complète pour toi : qui tu es, tes projets, tes décisions, tes règles, ta façon d'écrire. Tu n'as plus à tout réexpliquer à chaque conversation.

Tu n'as pas besoin de savoir coder. Claude fait l'installation et te pose des questions, une à la fois. Compte une bonne demi-heure de réponses.

## Ce qu'il te faut
- Un Mac ou un ordinateur sous Linux. Sous Windows, il faut WSL (non testé à ce jour).
- [Claude Code](https://claude.com/claude-code), installé et connecté à ton compte.
- Un compte [GitHub](https://github.com/signup) gratuit. C'est là que tes notes seront sauvegardées, en privé.

## Installer

1. Copie l'adresse de cette page GitHub.
2. Ouvre Claude Code dans ton dossier personnel.
3. Colle ce message, en mettant l'adresse à la place de `ADRESSE` :

```text
Installe-moi un second cerveau à partir de ce modèle : ADRESSE
Lis d'abord en entier son fichier DEMARRAGE.md (avec « gh » si la page est privée), puis suis-le étape par étape jusqu'au bout.
Crée mon propre dépôt privé, ne travaille jamais dans le modèle.
Pose-moi une question à la fois, et adapte tout à mon métier.
```

4. Réponds aux questions. Claude te demande ton accord avant de toucher à tes réglages.
5. À la fin, ouvre une nouvelle session et demande : « c'est quoi mes projets ? »

Interrompu en route ? Ouvre Claude Code et dis : « continue le démarrage de mon second cerveau ».

<details>
<summary>Installer sans l'aide de Claude</summary>

Clique sur « Use this template », crée un dépôt **privé**, puis lance ces commandes avec le nom de ton dépôt :

```bash
gh repo clone TON-COMPTE/TON-DEPOT ~/brain
```

```bash
bash ~/brain/install.sh
```

L'installation demande ton prénom, ton activité et l'emplacement. Ouvre ensuite Claude Code et dis « continue le démarrage de mon second cerveau ».
</details>

## Au quotidien

| Tu dis | Claude fait |
|---|---|
| « c'est quoi mes projets ? » | montre la liste et où en est chacun |
| « charge le projet X » | relit la fiche et propose la suite |
| « nouveau projet : … » | pose quelques questions et crée la fiche |
| « enregistre » | note l'état et les décisions, puis sauvegarde |
| « range le cerveau » | propose un ménage, une fois par mois |

Une règle valable partout n'est ajoutée qu'avec ton accord.

## Ce qui se passe sans que tu le demandes
- **À chaque session**, Claude lit tes règles, tes leçons et la fiche du projet ouvert.
- **À la fin d'une session de travail**, si tu as choisi cette option, Claude la relit et range ce qui est utile. Cela utilise ton forfait Claude.
- **À chaque enregistrement**, un contrôle refuse les mots de passe et clés qu'il reconnaît, et refuse d'envoyer tes notes vers un dépôt public ou qui n'est pas à toi. Il ne reconnaît pas tout : ne colle jamais un mot de passe.

## Vérifier, retirer

Vérifier que tout marche :

```bash
bash ~/brain/bin/brain-check.sh
```

Débrancher le cerveau de Claude, en gardant toutes tes notes :

```bash
bash ~/brain/install.sh --retirer
```

L'installation ne remplace aucun de tes réglages. Elle les complète, et garde une copie d'avant dans `~/.brain-backup`.

## Ce qu'il y a dedans

| Dossier | Contenu |
|---|---|
| `global/` | toi : activité, ton, goûts, règles, leçons |
| `projects/` | une fiche par projet |
| `notes/` | journal, idées, règles à valider |
| `skills/` | les tâches que Claude sait refaire |
| `archives/` | ce qui est fini |
| `modeles/` | les fiches vierges |
| `bin/`, `hooks/`, `curator/` | la mécanique, à laisser telle quelle |
| `DEMARRAGE.md` | le guide que suit Claude pour l'installation |
