#!/usr/bin/env bash
# Tailles limites : ce que l'agent lit à chaque session doit rester court.
#   bash ~/brain/bin/brain-budget.sh                       contrôle tout
#   bash ~/brain/bin/brain-budget.sh --staged [fichier…]   seulement ce qui va être enregistré
# Au-dessus de la cible : avertissement. Au-dessus de la limite : code de sortie 1, l'enregistrement est refusé.
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
budget() { # -> « cible limite » en octets, rien si le fichier n'est pas limité
  case "$1" in
    projects/*/About.md)   echo "8000 12000" ;;
    projects/*/Roadmap.md) echo "4000 8000" ;;
    global/lecons.md)      echo "3000 4000" ;;
    global/AGENTS.md)      echo "7500 9000" ;;
    AGENTS.md)             echo "8000 10000" ;;
  esac
}
if [ "${1:-}" = "--staged" ]; then
  shift; liste() { git -c core.quotePath=false diff --cached --name-only --diff-filter=AM -- "$@"; }
else liste() { git -c core.quotePath=false ls-files; }; fi
alerte=0; refus=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  read -r cible limite <<< "$(budget "$f")"; [ -n "${cible:-}" ] || continue
  taille=$(wc -c < "$f" | tr -d ' ')
  if [ "$taille" -gt "$limite" ]; then
    refus=1; echo "  TROP GROS   $f : $taille octets (limite $limite). Garde l'état, les règles et les décisions ; archive l'historique." >&2
  elif [ "$taille" -gt "$cible" ]; then
    alerte=1; echo "  À RÉSUMER   $f : $taille octets (cible $cible, limite $limite)" >&2
  fi
done < <(liste "$@")
[ $refus = 0 ] && [ $alerte = 0 ] && echo "Tailles : tout est bon."
exit $refus
