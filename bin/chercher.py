#!/usr/bin/env python3
"""Classe les fiches du cerveau par rapport à une question. Appelé par brain-chercher.sh.
Un mot rare compte plus qu'un mot courant ; un mot dans le titre ou le nom du dossier compte double."""
import math, os, re, sys, unicodedata
from collections import Counter

BRAIN = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))
VIDES = set("a ai au aux avec ce ces cet cette comment dans de des du elle en est et etre eux faire fait il ils je la le les "
            "leur lui ma mais me mes moi mon ne nos notre nous on ou par pas peux plus pour qu que quel quelle quels quelles qui "
            "quoi sa se ses si son sont sur ta te tes toi tu un une vos votre vous y the of and to for c d j l m n s t".split())
FINS = re.compile(r"(issements?|ements?|ations?|itions?|ateurs?|atrices?|iques?|ielles?|iels?|elles?|euses?|eurs?|ives?|ifs?|ees?|es|er|ez|ent|ants?|e|s|x)$")


def racine(m):
    if len(m) <= 3:
        return m
    r = FINS.sub("", m)
    return r if len(r) >= 4 else re.sub(r"[sx]$", "", m)


def mots(t):
    t = "".join(c for c in unicodedata.normalize("NFD", t.lower()) if not unicodedata.combining(c))
    return [racine(m) for m in re.findall(r"[a-z0-9]+", t) if m not in VIDES]


def documents():
    for dossier in ("global", "projects", "skills", "notes", "archives"):
        for racine_, sous, fichiers in os.walk(os.path.join(BRAIN, dossier)):
            sous[:] = [s for s in sous if not s.startswith(".")]
            for f in fichiers:
                if f.endswith(".md") and f != "README.md":
                    p = os.path.join(racine_, f)
                    yield os.path.relpath(p, BRAIN), open(p, encoding="utf-8", errors="replace").read()


question = " ".join(sys.argv[1:]).strip()
if not question:
    sys.exit('Usage : brain-chercher.sh "ta question"')
Q = set(mots(question))
docs = []
for chemin, texte in documents():
    titre = re.search(r"^# (.*)", texte, re.M)
    docs.append((chemin, texte, Counter(mots(texte + "\n" + " ".join(re.findall(r"^#+ (.*)", texte, re.M)) * 2)), set(mots(chemin.replace("About.md", "") + " " + (titre.group(1) if titre else "")))))
moyenne = sum(sum(d[2].values()) for d in docs) / max(1, len(docs)) or 1


def poids(m):
    n = sum(1 for d in docs if m in d[2] or m in d[3])
    return math.log(1 + (len(docs) - n + 0.5) / (n + 0.5))


resultats = []
for chemin, texte, compte, titre in docs:
    longueur = sum(compte.values())
    score, vus = 0.0, 0
    for m in Q:
        f = compte[m]
        if f or m in titre:
            vus += 1
            score += poids(m) * (f * 2.2 / (f + 1.2 * (0.25 + 0.75 * longueur / moyenne)) + (2 if m in titre else 0))
    if not vus:
        continue
    score *= 0.4 + 0.6 * vus / len(Q)
    if chemin.startswith(("archives", "notes")):
        score *= 0.75
    ligne = max(texte.split("\n"), key=lambda l: len(Q & set(mots(l))))
    resultats.append((score, chemin, ligne.strip()[:220]))
if not resultats:
    print("Aucune fiche trouvée. Essaie avec d'autres mots, ou pars du sommaire AGENTS.md.")
for _, chemin, ligne in sorted(resultats, reverse=True)[:8]:
    print(f"{chemin}\n    {ligne}")
