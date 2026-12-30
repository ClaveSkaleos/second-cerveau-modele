#!/usr/bin/env bash
# Vérifie que tout est en place : bash ~/brain/bin/brain-check.sh
# Chaque point affiche OK ou À CORRIGER avec quoi faire. Code de sortie 1 s'il reste un point à corriger.
BRAIN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; cd "$BRAIN" || exit 1
export GIT_TERMINAL_PROMPT=0
ko=0; ok() { echo "  OK          $1"; }; bad() { echo "  À CORRIGER  $1"; echo "              -> $2"; ko=1; }
echo "1. Raccourci ~/brain"
[ "$(cd "$HOME/brain" 2>/dev/null && pwd -P)" = "$(pwd -P)" ] && ok "~/brain mène ici" || bad "~/brain ne mène pas ici" "bash $BRAIN/install.sh"
echo "2. Règles lues par Claude Code"
grep -qF '@~/brain/global/AGENTS.md' "$HOME/.claude/CLAUDE.md" 2>/dev/null && ok "reliées dans ~/.claude/CLAUDE.md" || bad "non reliées" "bash $BRAIN/install.sh"
echo "3. Lecture automatique"
grep -qF 'brain/hooks/brain-lire.py' "$HOME/.claude/settings.json" 2>/dev/null && ok "branchée dans ~/.claude/settings.json" || bad "non branchée" "bash $BRAIN/install.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
printf '{"session_id":"essai","cwd":"%s"}' "$T" | BRAIN_ETAT="$T" BRAIN_ESSAI=1 python3 hooks/brain-lire.py | grep -q 'second cerveau' && ok "elle fonctionne" || bad "elle ne renvoie rien" "python3 $BRAIN/hooks/brain-lire.py < /dev/null"
echo "4. Relecture en fin de session (option)"
if grep -qF 'brain/hooks/brain-fin-session.py' "$HOME/.claude/settings.json" 2>/dev/null; then
  [ -s "$HOME/.brain-etat/panne" ] && bad "échoue depuis le $(sed -n 1p "$HOME/.brain-etat/panne")" "lis ~/.brain-etat/journal.log" || { command -v claude >/dev/null 2>&1 && ok "activée" || bad "activée, mais la commande « claude » est introuvable" "installe Claude Code dans le terminal, ou désactive : bash ~/brain/install.sh --fin-session non"; }
else echo "  Non activée (c'est un choix, pas une erreur)"; fi
echo "5. Dépôt en ligne"
bash bin/brain-depot.sh --force >/dev/null 2>"$T/depot"; case $? in
  0) case "$(git remote get-url origin)" in
       *github.com*) ok "privé et à toi" ;;
       /*|file://*)  ok "dossier local, rien ne part en ligne" ;;
       *)            ok "confirmé par toi, je ne peux pas le vérifier" ;;
     esac
     git fetch -q 2>/dev/null || bad "dépôt injoignable" "vérifie le réseau, puis gh auth setup-git"
     [ -z "$(git status --porcelain)" ] && [ -z "$(git rev-list '@{u}..HEAD' 2>&1)" ] && ok "tout est envoyé" || bad "des notes ne sont pas envoyées" "bash $BRAIN/bin/brain-save.sh \"mise à jour\"" ;;
  *) bad "$(cat "$T/depot")" "voir DEMARRAGE.md, étape 1" ;;
esac
echo "6. Champs à remplir"
RESTE="$(grep -rlF '[À REMPLIR' AGENTS.md global 2>/dev/null | tr '\n' ' ')"
[ -z "$RESTE" ] && ok "tout est rempli" || bad "il en reste dans : $RESTE" "dis à Claude : « continue le démarrage de mon second cerveau »"
echo "7. Projets"
[ -n "$(find projects archives -name About.md 2>/dev/null | head -1)" ] && ok "$(find projects -name About.md | wc -l | tr -d ' ') fiche(s) de projet" || bad "aucun projet" "dis à Claude : « nouveau projet »"
echo "8. Tailles"
bash bin/brain-budget.sh >/dev/null 2>"$T/tailles" && ok "aucun fichier trop gros" || bad "fichiers trop gros" "$(cat "$T/tailles")"
echo; [ $ko = 0 ] && echo "Tout est en place." || echo "Il reste des points à corriger."
exit $ko
