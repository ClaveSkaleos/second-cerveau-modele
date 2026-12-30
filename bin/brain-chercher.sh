#!/usr/bin/env bash
# Cherche dans le cerveau par mots (sans installation, sans IA, sans envoi de données).
#   bash ~/brain/bin/brain-chercher.sh "comment on facture un client"
exec python3 "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/chercher.py" "$@"
