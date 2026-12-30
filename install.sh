#!/usr/bin/env bash
# Relie ce cerveau à Claude Code sur cet ordinateur (Mac, Linux, ou Windows avec WSL). Relançable sans risque.
#   bash install.sh                 pose les questions, montre ce qui va changer, demande l'accord
#   bash install.sh --simuler       montre ce qui changerait, ne touche à rien
#   bash install.sh --retirer       enlève les branchements, garde toutes tes notes
# Pour un agent, après l'accord de la personne :
#   bash install.sh --oui --nom "…" --activite "…" [--dossier CHEMIN] [--fin-session oui|non]
command -v git >/dev/null 2>&1 || { echo "Git manque. Sur Mac : xcode-select --install" >&2; exit 1; }
python3 -c 'import sys; sys.exit(sys.version_info < (3, 8))' 2>/dev/null || { echo "Python 3.8 ou plus récent manque. Sur Mac : xcode-select --install" >&2; exit 1; }
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/bin/installer.py" "$@"
