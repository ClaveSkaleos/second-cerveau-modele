#!/usr/bin/env bash
# Enregistre le cerveau : contrôle du dépôt, des secrets et des tailles, puis envoi sur ton dépôt privé.
#   bash ~/brain/bin/brain-save.sh "projet : résumé court de ce qui est noté"
# Code de sortie 1 si quelque chose bloque : l'agent doit le dire à la personne.
export GIT_TERMINAL_PROMPT=0
BRAIN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$BRAIN" || exit 1
dit() { echo "Cerveau : $*"; }
bash bin/brain-depot.sh; DEPOT=$?      # 0 : bon, 1 : refusé, 2 : pas de dépôt en ligne
[ $DEPOT = 1 ] && exit 1

git add -A
if ! git diff --cached --quiet; then
  bash bin/brain-secrets.sh || { git reset -q; dit "REFUSÉ, un secret semble présent. Retire-le, puis relance." >&2; exit 1; }
  bash bin/brain-budget.sh --staged >/dev/null || { git reset -q; dit "REFUSÉ, un fichier est trop gros. Résume-le, puis relance." >&2; exit 1; }
  git commit -q -m "${1:-mise à jour}" || { dit "l'enregistrement local a échoué." >&2; exit 1; }
elif [ $DEPOT = 2 ] || [ -z "$(git rev-list '@{u}..HEAD' 2>/dev/null)" ]; then
  dit "rien à enregistrer."; exit 0
fi
[ $DEPOT = 2 ] && { dit "enregistré sur cet ordinateur seulement (pas de dépôt en ligne)."; exit 0; }

if git rev-parse -q --verify '@{u}' >/dev/null 2>&1; then
  if ! git pull --rebase -q; then
    git rebase --abort >/dev/null 2>&1   # ne jamais rester au milieu d'une fusion
    dit "gardé sur cet ordinateur, PAS envoyé (conflit ou réseau). Un agent peut régler : git -C $BRAIN pull --rebase" >&2; exit 1
  fi
fi
git push -q -u origin HEAD || { dit "gardé sur cet ordinateur, envoi refusé. À relancer : git -C $BRAIN push" >&2; exit 1; }
dit "enregistré et envoyé. ${1:-}"
