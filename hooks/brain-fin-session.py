#!/usr/bin/env python3
"""Lancé par Claude Code à la fin d'une session (SessionEnd), si l'option est activée.
Démarre la relecture en arrière-plan et rend la main tout de suite."""
import json, os, subprocess, sys

BRAIN = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
try:
    if not os.environ.get("BRAIN_CAPITALISE"):   # jamais sur les sessions lancées par la relecture elle-même
        session = json.load(sys.stdin).get("transcript_path") or ""
        if os.path.isfile(session):
            subprocess.Popen(["bash", os.path.join(BRAIN, "curator/capitaliser.sh"), session], stdin=subprocess.DEVNULL,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
except Exception:
    pass
