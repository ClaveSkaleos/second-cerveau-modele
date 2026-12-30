#!/usr/bin/env bash
# Cherche un secret (clé, jeton, clé privée) dans ce qui va être enregistré. Appelé par brain-save.sh et capitaliser.sh.
#   bash brain-secrets.sh [fichier…]   sans fichier : tout ce qui est prêt à être enregistré
# Code de sortie : 1 si un secret semble présent. Affiche les fichiers concernés, jamais le secret.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
MOTIF='(sk-[A-Za-z0-9_-]{20,}|sk_(live|test)_[A-Za-z0-9]{10,}|whsec_[A-Za-z0-9]{10,}|sbp_[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|AIza[A-Za-z0-9_-]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}|eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.|-----BEGIN [A-Z ]*PRIVATE KEY-----|[0-9a-f]{48,}|[?&](token|key|secret|api_key|access_token)=[A-Za-z0-9_.%-]{16,}|([Mm]ot de passe|[Pp]assword|[Mm][Dd][Pp]) *[:=] *[^ ]*[0-9][^ ]*)'
trouve=0
while IFS= read -r -d '' f; do
  if git diff --cached -U0 -- "$f" | grep -E '^\+' | grep -Eq -- "$MOTIF"; then
    echo "  Secret probable dans : $f" >&2; trouve=1
  fi
done < <(git diff --cached --name-only --diff-filter=AM -z -- "$@")
exit $trouve
