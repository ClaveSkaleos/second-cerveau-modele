#!/usr/bin/env bash
# Relecture de fin de session (option choisie à l'installation) : range ce qui est durable dans le cerveau.
#   bash capitaliser.sh <session.jsonl>   une session (lancé par hooks/brain-fin-session.py)
#   bash capitaliser.sh --rattrapage      les sessions terminées depuis 30 min que le hook a manquées (2 au plus)
# Claude travaille dans une COPIE du cerveau, sans terminal ni Git. Ce script vérifie ensuite (dossiers autorisés,
# secrets, tailles) puis envoie. Il n'écrit que dans projects/ et notes/a-valider.md : une règle générale attend ton accord.
# Consomme ton forfait Claude. Journal : ~/.brain-etat/journal.log
set -u
export PATH="$HOME/.local/bin:$HOME/.claude/local:/opt/homebrew/bin:/usr/local/bin:$PATH"
export BRAIN_CAPITALISE=1 GIT_TERMINAL_PROMPT=0
BRAIN="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ETAT="${BRAIN_ETAT:-$HOME/.brain-etat}"; FAITES="$ETAT/relues"; mkdir -p "$FAITES"
SESSIONS="${CLAUDE_PROJECTS:-$HOME/.claude/projects}"
CLAUDE_BIN="${CLAUDE_BIN:-claude}"; MODELE="${BRAIN_MODELE:-sonnet}"
log() { echo "$(date '+%F %T') $*" >> "$ETAT/journal.log"; }
mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1"; }
[ -f "$FAITES/.depuis" ] || date +%s > "$FAITES/.depuis"   # on ne relit jamais ce qui précède l'installation

if [ "${1:-}" = "--rattrapage" ]; then
  depuis="$(cat "$FAITES/.depuis")"; maintenant="$(date +%s)"; n=0
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    m="$(mtime "$f")"; [ "$m" -gt "$depuis" ] || break      # triées de la plus récente à la plus ancienne
    vue="$(cat "$FAITES/$(basename "$f" .jsonl).vu" 2>/dev/null || echo 0)"
    [ "$m" -gt "$vue" ] && [ $((maintenant - m)) -gt 1800 ] || continue
    bash "${BASH_SOURCE[0]}" "$f" </dev/null; [ $? = 3 ] || n=$((n+1))
    [ "$n" -ge 2 ] && break                                 # coût borné
  done < <(ls -t "$SESSIONS"/*/*.jsonl 2>/dev/null)
  exit 0
fi

F="${1:-}"; [ -f "$F" ] || exit 0
SID="$(basename "$F" .jsonl)"; COURT="${SID:0:8}"
panne() { # garde la date du premier échec et compte les suivants ; annoncé en début de session par hooks/brain-lire.py
  local d n; d="$(sed -n 1p "$ETAT/panne" 2>/dev/null)"; n="$(sed -n 2p "$ETAT/panne" 2>/dev/null)"
  printf '%s\n%s\n' "${d:-$(date '+%F %H:%M')}" "$(( ${n:-0} + 1 ))" > "$ETAT/panne"; log "$COURT : ÉCHEC, $*"; exit 1
}

# Une relecture à la fois. Un verrou dont le programme est mort est repris.
VERROU="$ETAT/relecture.verrou"
if ! mkdir "$VERROU" 2>/dev/null; then
  P="$(cat "$VERROU/pid" 2>/dev/null)"; AGE=$(( $(date +%s) - $(mtime "$VERROU" 2>/dev/null || date +%s) ))
  if { [ -n "$P" ] && ! kill -0 "$P" 2>/dev/null; } || [ "$AGE" -gt 7200 ]; then
    rm -rf "$VERROU"; mkdir "$VERROU" 2>/dev/null || exit 0
  else exit 0; fi   # le rattrapage repassera
fi
echo $$ > "$VERROU/pid"
TMP="$(mktemp -d "$ETAT/copie.XXXXXX")"; COPIE="$TMP/brain"
nettoyer() { cd /; git -C "$BRAIN" worktree remove --force "$COPIE" >/dev/null 2>&1; rm -rf "$TMP" "$VERROU"; git -C "$BRAIN" worktree prune >/dev/null 2>&1; }
trap nettoyer EXIT

DEPUIS="$(cat "$FAITES/$SID" 2>/dev/null || echo 0)"; DATE_F="$(mtime "$F")"
[ "$DATE_F" -gt "$DEPUIS" ] || exit 0
vue() { echo "$DATE_F" > "$FAITES/$SID.vu"; }
finie() { vue; echo "$DATE_F" > "$FAITES/$SID"; cat "$TMP/nouveaux" >> "$FAITES/.messages" 2>/dev/null; rm -f "$ETAT/panne"; }

mkdir -p "$TMP/p/s" "$TMP/lire"; ln -s "$F" "$TMP/p/s/$SID.jsonl"
INFO="$(CLAUDE_PROJECTS="$TMP/p" DIGEST_VUS="$FAITES/.messages" DIGEST_NOUVEAUX="$TMP/nouveaux" \
  python3 "$BRAIN/curator/digest.py" "$DEPUIS" "$TMP/lire/session.md" 2>>"$ETAT/journal.log")"
nombre() { echo "$INFO" | sed -n "s/.*$1=\([0-9]*\).*/\1/p"; }
MESSAGES="$(nombre messages)"; PARTIES="$(nombre parties)"
[ -n "$MESSAGES" ] || panne "lecture de la session impossible"
# Une simple question ne se relit pas : il faut 3 messages, ou un fichier modifié
if [ "$MESSAGES" = 0 ] || { [ "$MESSAGES" -lt 3 ] && ! grep -Eq '"name": ?"(Edit|Write|NotebookEdit)"' "$F"; }; then
  vue; log "$COURT : rien à relire ($MESSAGES message(s))"; exit 3
fi

command -v "$CLAUDE_BIN" >/dev/null 2>&1 || panne "commande claude introuvable"
cd "$BRAIN" || exit 1
bash bin/brain-depot.sh >/dev/null 2>&1 || panne "dépôt en ligne absent ou refusé (bash ~/brain/bin/brain-depot.sh)"
BRANCHE="$(git symbolic-ref --short HEAD 2>/dev/null)" || panne "cerveau dans un état Git inattendu"
git fetch -q origin 2>/dev/null || panne "dépôt injoignable"
git worktree prune; git worktree add -q --detach "$COPIE" "origin/$BRANCHE" 2>/dev/null || panne "copie impossible"
mkdir -p "$COPIE/.tmp"; cp "$TMP"/lire/session-*.md "$COPIE/.tmp/"; cd "$COPIE" || exit 1

CONSIGNE="$(cat "$BRAIN/curator/capitaliser.md")"
PLEINES="$(find projects -name About.md -size +11000c | tr '\n' ' ')"
[ -n "$PLEINES" ] && CONSIGNE="$CONSIGNE

Fiches pleines : $PLEINES. N'y ajoute rien : mets la ligne dans Solutions.md à côté."
for ((d=1; d<=PARTIES; d+=4)); do   # une longue session est lue en entier, par lots de 4 fichiers
  LISTE=""; for ((k=d; k<d+4 && k<=PARTIES; k++)); do LISTE="$LISTE .tmp/session-$k.md"; done
  [ "$d" -gt 1 ] && LISTE="$LISTE. Le début de cette session a déjà été relu et noté : complète, ne répète pas"
  perl -e 'alarm shift; exec @ARGV' 1500 "$CLAUDE_BIN" -p "$CONSIGNE

Date : $(date +%F). Session à relire, lis chaque fichier en entier et dans l'ordre :$LISTE." \
    --safe-mode --no-session-persistence --model "$MODELE" --tools "Read,Edit,Write,Glob,Grep" \
    --allowedTools "Read,Edit,Write,Glob,Grep" --permission-mode acceptEdits </dev/null >"$TMP/rapport.txt" 2>&1 \
    || panne "claude : $(tail -c 300 "$TMP/rapport.txt" | tr '\n' ' ')"
done

# Vérifications faites par le script, pas par le modèle. Un fichier refusé n'emporte pas les autres.
git add -A
refuser() { log "$COURT : $1 non enregistré ($2)"; git reset -q -- "$1"; git checkout -q -- "$1" 2>/dev/null || rm -f -- "$1"; }
while IFS=$'\t' read -r etat f; do
  [ -n "$f" ] || continue
  if [ "$etat" = D ] || ! printf '%s' "$f" | grep -Eq '^(projects/.+\.md|notes/a-valider\.md)$'; then refuser "$f" "hors des dossiers autorisés"
  elif ! bash "$COPIE/bin/brain-secrets.sh" "$f" 2>/dev/null; then refuser "$f" "secret probable"
  elif ! bash "$COPIE/bin/brain-budget.sh" --staged "$f" >/dev/null 2>&1; then refuser "$f" "trop gros"; fi
done <<< "$(git -c core.quotePath=false diff --cached --name-status --no-renames)"
if git diff --cached --quiet; then finie; log "$COURT : rien de durable à noter"; exit 0; fi

FICHIERS="$(git -c core.quotePath=false diff --cached --name-only | tr '\n' ' ')"
git commit -q -m "relecture : session $COURT" || panne "enregistrement impossible"
git pull --rebase -q origin "$BRANCHE" 2>/dev/null && git push -q origin "HEAD:$BRANCHE" 2>/dev/null \
  || { git rebase --abort >/dev/null 2>&1; panne "envoi impossible"; }
finie; log "$COURT : noté : $FICHIERS"
[ -z "$(git -C "$BRAIN" status --porcelain)" ] && git -C "$BRAIN" pull --ff-only -q >/dev/null 2>&1
exit 0
