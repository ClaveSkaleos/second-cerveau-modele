#!/usr/bin/env bash
# Garde-fou : refuse d'envoyer tes notes ailleurs que dans TON dépôt privé.
#   bash ~/brain/bin/brain-depot.sh              contrôle (une fois par adresse, puis mémorisé)
#   bash ~/brain/bin/brain-depot.sh --confirme   dépôt hors GitHub : la personne a confirmé qu'il est privé et à elle
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
URL="$(git remote get-url origin 2>/dev/null)"
[ -n "$URL" ] || { echo "Dépôt : aucun dépôt en ligne relié. Tes notes restent sur cet ordinateur (voir DEMARRAGE.md, étape 1)." >&2; exit 2; }
[ "${1:-}" != "--force" ] && [ "$(git config brain.depot)" = "$URL" ] && exit 0
case "$URL" in
  *github.com*)
    command -v gh >/dev/null 2>&1 || { echo "Dépôt : l'outil « gh » manque, impossible de vérifier que le dépôt est privé et à toi. Installe-le (https://cli.github.com), puis relance." >&2; exit 1; }
    INFO="$(GH_PROMPT_DISABLED=1 gh repo view "$URL" --json isPrivate,isTemplate,viewerPermission --jq '[.isPrivate,.isTemplate,.viewerPermission]|join(" ")' 2>/dev/null)" \
      || { echo "Dépôt : GitHub ne répond pas ou tu n'es pas connecté (gh auth login)." >&2; exit 1; }
    read -r PRIVE MODELE DROIT <<< "$INFO"
    [ "$MODELE" = "false" ] || { echo "Dépôt : REFUSÉ, c'est encore le dépôt MODÈLE, pas le tien. Tes notes seraient lues par d'autres. Crée ton propre dépôt privé (DEMARRAGE.md, étape 1)." >&2; exit 1; }
    [ "$PRIVE" = "true" ] || { echo "Dépôt : REFUSÉ, ce dépôt est PUBLIC. Passe-le en privé sur GitHub, puis relance." >&2; exit 1; }
    [ "$DROIT" = "ADMIN" ] || { echo "Dépôt : REFUSÉ, ce dépôt appartient à quelqu'un d'autre. Utilise le tien." >&2; exit 1; }
    ;;
  /*|file://*) ;;  # dossier local : rien ne part en ligne
  *) [ "${1:-}" = "--confirme" ] || [ "$(git config brain.depot)" = "$URL" ] || { echo "Dépôt : je ne sais pas vérifier $URL. S'il est privé et à toi : bash ~/brain/bin/brain-depot.sh --confirme" >&2; exit 1; } ;;
esac
git config brain.depot "$URL"
echo "Dépôt : vérifié ($URL)."
