#!/usr/bin/env python3
"""Installation du second cerveau. Voir install.sh.
Règle : rien d'existant n'est remplacé. On ajoute un bloc à CLAUDE.md et des lignes à settings.json, après copie de
sauvegarde dans ~/.brain-backup/<date>/ et accord. Un skill ou un dossier du même nom déjà présent est laissé tel quel."""
import argparse, json, os, re, shutil, subprocess, sys, time

HOME = os.path.expanduser("~")
ICI = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
RACCOURCI = os.path.join(HOME, "brain")
CLAUDE = os.path.join(HOME, ".claude", "CLAUDE.md")
REGLAGES = os.path.join(HOME, ".claude", "settings.json")
SKILLS = os.path.join(HOME, ".claude", "skills")
ETAT = os.path.join(HOME, ".brain-etat")
SAUVEGARDE = os.path.join(HOME, ".brain-backup", time.strftime("%Y%m%d-%H%M%S"))
DEBUT, IMPORT, FIN = "<!-- second cerveau : début -->", "@~/brain/global/AGENTS.md", "<!-- second cerveau : fin -->"
HOOKS = {"UserPromptSubmit": "brain-lire.py", "SessionEnd": "brain-fin-session.py"}
CHAMPS = {"nom": "[À REMPLIR : prénom]", "activite": "[À REMPLIR : activité en une phrase]"}
FICHES = ["AGENTS.md", "global/AGENTS.md", "global/moi.md"]

p = argparse.ArgumentParser(prog="install.sh", description="Relie ce second cerveau à Claude Code.")
p.add_argument("--nom"); p.add_argument("--activite")
p.add_argument("--dossier", help="où ranger le cerveau (par défaut : là où il est)")
p.add_argument("--fin-session", choices=["oui", "non"], help="relecture automatique en fin de session (utilise ton forfait Claude)")
p.add_argument("--simuler", action="store_true"); p.add_argument("--oui", action="store_true"); p.add_argument("--retirer", action="store_true")
A = p.parse_args()
DIALOGUE = sys.stdin.isatty() and not A.oui and not A.simuler


def stop(message):
    sys.exit(f"ARRÊT : {message}\nRien n'a été modifié.")


def demander(question):
    try:
        return input(question).strip()
    except (EOFError, KeyboardInterrupt):
        print(); stop("installation interrompue.")


def lire(chemin):
    try:
        with open(chemin, encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        return ""


def ecrire(chemin, texte):
    """Copie l'ancien fichier dans la sauvegarde, puis écrit."""
    if os.path.exists(chemin):
        copie = os.path.join(SAUVEGARDE, os.path.relpath(chemin, HOME))
        os.makedirs(os.path.dirname(copie), exist_ok=True)
        if not os.path.exists(copie):   # la première copie est la bonne : l'état d'avant l'installation
            shutil.copy2(chemin, copie)
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8") as f:
        f.write(texte)


def court(chemin):
    return "~" + chemin[len(HOME):] if chemin.startswith(HOME + os.sep) else chemin


def meme(a, b):
    return os.path.realpath(a) == os.path.realpath(b)


def reglages():
    texte = lire(REGLAGES)
    try:
        d = json.loads(texte) if texte.strip() else {}
        if not isinstance(d, dict) or not isinstance(d.get("hooks", {}), dict):
            raise ValueError
        return d
    except ValueError:
        stop(f"{court(REGLAGES)} n'est pas lisible (JSON abîmé). Fais-le réparer d'abord.")


def a_hook(d, evenement):
    return any(f"brain/hooks/{HOOKS[evenement]}" in h.get("command", "") for g in d.get("hooks", {}).get(evenement, []) for h in g.get("hooks", []))


def ajouter_hook(d, evenement):
    d.setdefault("hooks", {}).setdefault(evenement, []).append(
        {"hooks": [{"type": "command", "command": f'python3 "$HOME/brain/hooks/{HOOKS[evenement]}"', "timeout": 20}]})


def oter_hook(d, evenement):
    groupes = d.get("hooks", {}).get(evenement, [])
    for g in groupes:
        g["hooks"] = [h for h in g.get("hooks", []) if f"brain/hooks/{HOOKS[evenement]}" not in h.get("command", "")]
    groupes = [g for g in groupes if g["hooks"]]
    if groupes:
        d["hooks"][evenement] = groupes
    else:
        d.get("hooks", {}).pop(evenement, None)
    if not d.get("hooks", True):
        del d["hooks"]


def sauver_reglages(d):
    ecrire(REGLAGES, json.dumps(d, indent=2, ensure_ascii=False) + "\n")


def activer_fin(oui):
    os.makedirs(ETAT, exist_ok=True)
    marque = os.path.join(ETAT, "fin-session-active")
    if oui:
        open(marque, "w").close()
    elif os.path.exists(marque):
        os.remove(marque)


def accord(question):
    return demander(question + " [o/n] ").lower() in ("o", "oui", "y", "yes")


def appliquer(actions):
    if not actions:
        print("\nTout est déjà en place, rien à changer."); return
    print("\nCe qui va être fait :")
    for i, (texte, _) in enumerate(actions, 1):
        print(f"  {i}. {texte}")
    if A.simuler:
        print("\nSimulation : rien n'a été modifié."); return
    if not A.oui:
        if not DIALOGUE:
            stop("il faut l'accord de la personne. Montre-lui cette liste, puis relance avec --oui.")
        if not accord("\nD'accord ?"):
            stop("tu as dit non.")
    for _, faire in actions:
        faire()
    if os.path.isdir(SAUVEGARDE):
        print(f"\nSauvegarde des fichiers d'avant : {court(SAUVEGARDE)}")


# --- Retirer les branchements ---
if A.retirer:
    actions, d = [], reglages()
    texte = lire(CLAUDE)
    if DEBUT in texte:
        reste = re.sub(r"\n*" + re.escape(DEBUT) + r".*?" + re.escape(FIN) + r"\n?", "\n", texte, flags=re.S)
        actions.append((f"Retirer le bloc « second cerveau » de {court(CLAUDE)}, garder le reste", lambda: ecrire(CLAUDE, reste if reste.strip() else "")))
    presents = [e for e in HOOKS if a_hook(d, e)]
    if presents:
        actions.append((f"Retirer la lecture automatique de {court(REGLAGES)}, garder le reste", lambda: ([oter_hook(d, e) for e in HOOKS], sauver_reglages(d), activer_fin(False))))
    for nom in sorted(os.listdir(SKILLS)) if os.path.isdir(SKILLS) else []:
        lien = os.path.join(SKILLS, nom)
        if os.path.islink(lien) and os.path.realpath(lien).startswith(os.path.join(ICI, "skills") + os.sep):
            actions.append((f"Retirer le lien {court(lien)}", lambda l=lien: os.remove(l)))
    appliquer(actions)
    if actions and not A.simuler:
        print("Débranché. Tes notes sont toujours dans", court(ICI))
    sys.exit(0)

# --- 1. Les trois questions ---
contenu = "".join(lire(os.path.join(ICI, f)) for f in FICHES)
manque = {c: m for c, m in CHAMPS.items() if m in contenu}
if DIALOGUE:
    print("Installation de ton second cerveau. Rien ne change sans ton accord.\n")
    if "nom" in manque and not A.nom:
        A.nom = demander("Ton prénom : ")
    if "activite" in manque and not A.activite:
        A.activite = demander("Ton activité en une phrase : ")
    if not A.dossier:
        A.dossier = demander(f"Où ranger le cerveau ? (Entrée pour le laisser ici : {court(ICI)}) ") or None
for c in ("nom", "activite"):
    v = " ".join((getattr(A, c) or "").split())
    setattr(A, c, v)
    if c in manque and not v and not A.simuler:
        stop(f"il manque --{c} \"…\".")

cible = os.path.abspath(os.path.expanduser(A.dossier)) if A.dossier else ICI
deplacer = not meme(cible, ICI)
if deplacer and os.path.lexists(cible):
    stop(f"{court(cible)} existe déjà. Choisis un autre chemin.")
if deplacer and (cible + os.sep).startswith(ICI + os.sep):
    stop("ce chemin est à l'intérieur du cerveau lui-même.")
if os.path.lexists(RACCOURCI) and not meme(RACCOURCI, ICI):
    if os.path.islink(RACCOURCI) and not os.path.exists(RACCOURCI):
        stop("~/brain est un raccourci cassé. Retire-le (rm ~/brain), puis relance.")
    stop("~/brain existe déjà et contient autre chose. Je n'y touche pas : renomme-le d'abord.")

d = reglages()
fin_active = a_hook(d, "SessionEnd")
if DIALOGUE and A.fin_session is None and not fin_active:
    A.fin_session = "oui" if accord("Relire chaque session à la fin pour ranger ce qui est utile ? (conseillé, utilise ton forfait Claude)") else "non"

# --- 2. La liste des changements ---
actions = []
if deplacer:
    def faire_deplacement():
        lien = os.path.islink(RACCOURCI)
        os.makedirs(os.path.dirname(cible), exist_ok=True)
        shutil.move(ICI, cible)
        if lien:
            os.remove(RACCOURCI)
    actions.append((f"Déplacer le cerveau de {court(ICI)} vers {court(cible)}", faire_deplacement))
if cible != RACCOURCI and (deplacer or not meme(cible, RACCOURCI)):
    actions.append((f"Créer le raccourci ~/brain vers {court(cible)}", lambda: os.symlink(cible, RACCOURCI)))
if manque and any(getattr(A, c) for c in manque):
    def remplir():
        for f in FICHES:
            chemin = os.path.join(cible, f)
            texte = neuf = lire(chemin)
            for c, m in manque.items():
                if getattr(A, c):
                    neuf = neuf.replace(m, getattr(A, c))
            if neuf != texte:
                with open(chemin, "w", encoding="utf-8") as s:
                    s.write(neuf)
    actions.append(("Écrire le prénom et l'activité dans les fiches du cerveau", remplir))
actuel = lire(CLAUDE)
if IMPORT not in actuel:
    bloc = f"{DEBUT}\n{IMPORT}\n{FIN}\n"
    ou = "Ajouter 3 lignes à la fin de ton fichier existant" if actuel.strip() else "Créer"
    actions.append((f"{ou} {court(CLAUDE)} pour que Claude lise les règles du cerveau", lambda: ecrire(CLAUDE, (actuel.rstrip("\n") + "\n\n" if actuel.strip() else "") + bloc)))
if not a_hook(d, "UserPromptSubmit"):
    ajouter_hook(d, "UserPromptSubmit")
    garde = " (tes réglages existants sont gardés)" if os.path.exists(REGLAGES) else ""
    actions.append((f"Brancher la lecture automatique dans {court(REGLAGES)}{garde}", lambda: sauver_reglages(d)))
if A.fin_session == "oui" and not fin_active:
    ajouter_hook(d, "SessionEnd")
    actions.append((f"Activer la relecture de fin de session dans {court(REGLAGES)} (utilise ton forfait Claude)", lambda: (sauver_reglages(d), activer_fin(True))))
elif A.fin_session == "non" and fin_active:
    oter_hook(d, "SessionEnd")
    actions.append(("Désactiver la relecture de fin de session", lambda: (sauver_reglages(d), activer_fin(False))))
if os.path.realpath(SKILLS) != os.path.join(ICI, "skills"):
    for nom in sorted(os.listdir(os.path.join(ICI, "skills"))):
        if not os.path.isfile(os.path.join(ICI, "skills", nom, "SKILL.md")):
            continue
        source, lien = os.path.join(RACCOURCI, "skills", nom), os.path.join(SKILLS, nom)
        if os.path.islink(lien) and os.readlink(lien) == source:
            continue
        if os.path.lexists(lien):
            print(f"À savoir : tu as déjà un skill « {nom} », je le laisse. Celui du cerveau n'est pas relié.")
            continue
        actions.append((f"Relier le skill « {nom} »", lambda s=source, l=lien: (os.makedirs(SKILLS, exist_ok=True), os.symlink(s, l))))
if not subprocess.run(["git", "-C", ICI, "config", "user.email"], capture_output=True).stdout.strip():
    actions.append(("Donner une signature à l'historique du cerveau (seulement dans ce dossier)", lambda: [
        subprocess.run(["git", "-C", cible, "config", k, v]) for k, v in (("user.name", A.nom or "Second cerveau"), ("user.email", "second-cerveau@localhost"))]))

appliquer(actions)
if not A.simuler:
    print("\nInstallé. Contrôle : bash ~/brain/bin/brain-check.sh")
