# Skills

Un skill est un dossier avec un `SKILL.md` : il apprend à l'agent une tâche qui revient souvent. Source unique : ce dossier. `install.sh` relie chaque skill à Claude Code.

| Skill | Rôle | Origine |
|---|---|---|
| `brain` | Charger, créer, enregistrer et ranger les projets du cerveau. | fourni |

## Créer un skill
Seulement pour une tâche déjà faite au moins deux fois, et avec l'accord de la personne.
1. Crée `skills/<nom-en-minuscules>/SKILL.md`. En tête : `name` et `description` (ce que ça fait, puis « À utiliser quand… » avec les mots qu'elle emploie).
2. Écris les étapes, ce qu'il faut lire avant, ce qu'il faut montrer à la fin, et ce qui demande son accord.
3. Ajoute une ligne au tableau ci-dessus, puis `bash ~/brain/install.sh --oui` et essaie-le dans une nouvelle session.

## Ajouter un skill public
Un skill est une suite d'ordres donnés à l'agent : lis tous ses fichiers avant de l'installer, et demande l'accord. Clone le dépôt d'origine dans `~/brain/.tmp/`, copie seulement le dossier voulu dans `skills/`, avec le fichier de licence du dépôt, et note l'origine dans le tableau.

Dépôts connus, licence vérifiée en décembre 2026 (à revérifier au moment d'installer) :

| Besoin | Dépôt GitHub | Licence |
|---|---|---|
| Animations et finition d'interfaces | `emilkowalski/skills` | MIT |
| Design de pages web | `Leonxlnx/taste-skill` | MIT |
| Vidéos fabriquées avec du code | `heygen-com/hyperframes` | Apache 2.0 |
| Paiements Stripe | `stripe/ai` | MIT |
| Trouver d'autres skills | `vercel-labs/skills` | MIT |
