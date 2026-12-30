---
name: brain
description: Le second cerveau de la personne (~/brain), depuis n'importe quel dossier. À utiliser quand elle dit « charge le projet X », « nouveau projet », « enregistre », « c'est quoi mes projets », « range le cerveau », « continue le démarrage de mon second cerveau », ou /brain.
---

# /brain

Commence par `git -C ~/brain pull --rebase -q` (s'il échoue, dis-le et continue), puis lis `~/brain/AGENTS.md`. S'il reste « À REMPLIR » dans `~/brain/global/moi.md`, propose de continuer `~/brain/DEMARRAGE.md`.

- **Rien, ou « mes projets »** : montre la carte des projets avec leur statut, puis « Lequel on charge ? ».
- **charge <projet>** : trouve son dossier (nom approché accepté), lis `About.md` et `Roadmap.md`. Réponds en 3 lignes : où ça en est, ce qui est ouvert, la suite proposée.
- **nouveau projet <nom>** : vérifie qu'il n'existe pas déjà. Pose 3 à 5 questions courtes, une à la fois (but, pour qui, échéance, à quoi ressemble « fini », dossier de travail sur l'ordinateur). Copie `modeles/About.md` dans `projects/<nom-du-dossier-de-travail>/`, remplis-le, ajoute une ligne à la carte d'`AGENTS.md`. `Roadmap.md` seulement s'il y a de vraies étapes.
- **enregistre** : à partir de la conversation, mets à jour l'`About.md` du projet (état, décisions avec raison et date, règles nouvelles) et le journal du jour. Une règle qui vaut partout se propose dans `notes/a-valider.md`. Puis `bash ~/brain/bin/brain-save.sh "<projet> : <résumé>"`. Dis en 2 lignes ce qui est noté.
- **range le cerveau** : suis `~/brain/curator/ranger.md`.
- **Une question** : `bash ~/brain/bin/brain-chercher.sh "la question"`, lis les fiches trouvées, réponds en citant le fichier.

Si `brain-save.sh` refuse, dis exactement pourquoi et règle la cause. Ne contourne jamais un refus lié à un secret ou au dépôt.
