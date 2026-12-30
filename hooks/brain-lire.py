#!/usr/bin/env python3
"""Lancé par Claude Code à chaque message (UserPromptSubmit). Ce qui est affiché est donné à l'agent.
- met le cerveau à jour depuis GitHub, au plus toutes les 5 minutes et seulement s'il n'a pas de changement en cours ;
- au premier message d'une session : leçons, propositions à valider et fiche du projet du dossier ouvert.
Ne bloque jamais : toute erreur est ignorée."""
import json, os, re, subprocess, sys, time, unicodedata

BRAIN = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
ETAT = os.environ.get("BRAIN_ETAT") or os.path.expanduser("~/.brain-etat")
ESSAI = bool(os.environ.get("BRAIN_ESSAI"))   # contrôle par brain-check.sh : ni réseau, ni tâche de fond


def lire(chemin):
    try:
        with open(os.path.join(BRAIN, chemin), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def git(*args, delai=10):
    return subprocess.run(["git", "-C", BRAIN, *args], capture_output=True, text=True, timeout=delai,
                          env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})


def mettre_a_jour():
    marque = os.path.join(ETAT, "derniere-mise-a-jour")
    if os.path.exists(marque) and time.time() - os.path.getmtime(marque) < 300:
        return
    open(marque, "w").close()
    if not git("status", "--porcelain").stdout.strip():
        git("pull", "--ff-only", "-q")


def couper(texte, limite):
    b = texte.encode()
    return texte if len(b) <= limite else b[:limite].decode(errors="ignore") + "\n[… coupé : lis la suite dans le fichier]"


def simple(nom):
    """« Pâtisserie Durand » et « patisserie-durand » désignent le même projet."""
    nom = "".join(c for c in unicodedata.normalize("NFD", nom.lower()) if not unicodedata.combining(c))
    return re.sub(r"[\s_]+", "-", nom)


def fiche(cwd):
    """La fiche dont le dossier porte le nom d'un des dossiers du chemin de travail (le plus précis d'abord)."""
    trouves = {}
    for racine, sous, fichiers in os.walk(os.path.join(BRAIN, "projects")):
        if "About.md" in fichiers:
            trouves.setdefault(simple(os.path.basename(racine)), racine)
    for nom in reversed([p for p in cwd.split(os.sep) if p]):
        if (cle := simple(nom)) in trouves:
            return os.path.relpath(trouves[cle], BRAIN)
    return None


def principal():
    try:
        entree = json.load(sys.stdin)
    except ValueError:
        entree = {}
    os.makedirs(ETAT, exist_ok=True)
    if not ESSAI:
        try:
            mettre_a_jour()
        except Exception:
            pass
    session = re.sub(r"[^\w-]", "_", str(entree.get("session_id") or "inconnue"))
    vues = os.path.join(ETAT, "sessions")
    os.makedirs(vues, exist_ok=True)
    if os.path.exists(os.path.join(vues, session)):
        return
    open(os.path.join(vues, session), "w").close()
    for v in os.listdir(vues):   # ménage : 30 jours
        if time.time() - os.path.getmtime(os.path.join(vues, v)) > 30 * 86400:
            os.remove(os.path.join(vues, v))

    print("[Lu automatiquement dans le second cerveau, ~/brain. Sommaire : ~/brain/AGENTS.md]")
    if "[À REMPLIR" in lire("global/moi.md"):
        print("Il n'est pas encore configuré. Traite d'abord la demande en cours ; puis propose de continuer le démarrage (~/brain/DEMARRAGE.md).")
    lecons = "\n".join(l for l in lire("global/lecons.md").split("\n") if l.startswith("- "))
    if lecons:
        print("\nLeçons valables partout (global/lecons.md) :\n" + couper(lecons, 4000))
    attente = [l[:300] for l in lire("notes/a-valider.md").split("\n") if l.startswith("- ")]
    if attente:
        print(f"\n{len(attente)} règle(s) proposée(s), PAS validées : ne les applique pas. À la fin de ta réponse, demande l'accord en une ligne "
              "chacune. Oui : range-la à sa destination. Non : retire-la. Puis brain-save.sh.\n" + "\n".join(attente[:5]))
    panne = os.path.join(ETAT, "panne")
    if os.path.exists(panne) and len(lignes := open(panne, encoding="utf-8").read().split("\n")) > 1 and int(lignes[1] or 0) >= 3:
        print(f"\nATTENTION : la relecture de fin de session échoue depuis le {lignes[0]}. Dis-le et propose de réparer (journal : ~/.brain-etat/journal.log).")

    cwd = os.path.realpath(entree.get("cwd") or "/")
    if not (cwd == BRAIN or cwd.startswith(BRAIN + os.sep)) and (dossier := fiche(cwd)):
        about = re.sub(r"\A---\n.*?\n---\n", "", lire(f"{dossier}/About.md"), flags=re.S)
        about = re.sub(r"^## (Decisions|Décisions)\b.*?(?=^## |\Z)", "## Decisions : lis-les dans le fichier avant de proposer un changement.\n\n", about, flags=re.S | re.M)
        print(f"\nFiche du projet ouvert ({dossier}/About.md) :\n" + couper(about.strip(), 5000))
        if route := lire(f"{dossier}/Roadmap.md"):
            print("\nRoadmap.md :\n" + couper(route.strip(), 1500))

    if not ESSAI and os.path.exists(os.path.join(ETAT, "fin-session-active")) and not os.environ.get("BRAIN_CAPITALISE"):
        subprocess.Popen(["bash", os.path.join(BRAIN, "curator/capitaliser.sh"), "--rattrapage"], stdin=subprocess.DEVNULL,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)


try:
    principal()
except Exception:
    pass
