# Génère navire.sculta : mêmes courbes de coque que ToyModels (BOW, STERN, BEAM, KEEL).
import math
BOW, STERN, BEAM, KEEL = 1.95, 1.7, 0.98, 0.32
def hw(x):
    if x >= 0:
        u = min(max(x / BOW, 0), 1); return BEAM * max(0, 1 - u**2.2) ** 0.5
    w = min(max(-x / STERN, 0), 1); return BEAM * max(0, 1 - w**3.5) ** 0.28
def gh(x):
    u = min(max(x / BOW, 0), 1); w = min(max(-x / STERN, 0), 1)
    return 0.5 + 0.32 * u * u + 0.22 * w * w
N, K = 30, 14
xs = [-STERN + (BOW + STERN) * i / N for i in range(N + 1)]
def f(v): return "%.4f" % v
def pts(p): return "[" + ",".join("(%s,%s)" % (f(a), f(b)) for a, b in p) + "]"
def loft(secs): return "loft([" + ",".join("(%s,%s)" % (f(x), pts(p)) for x, p in secs) + "]) | rot(90,0,0) | rot(0,0,90)"
def section(x, grow=0.0):
    h = max(hw(x), 0.035) + grow; g = gh(x); p = []
    for k in range(K + 1):
        a = math.pi * k / K; ca = math.cos(a)
        z = h * math.copysign(abs(ca) ** 0.45, ca) if abs(ca) > 1e-9 else 0.0
        y = g - (g + KEEL + grow) * (math.sin(a) ** 0.8)
        p.append((z, y + (grow * 0.3 if k in (0, K) else 0)))
    return p
hull = loft([(x, section(x)) for x in xs])
big = loft([(x, section(x, 0.025)) for x in xs])
inner = [x for x in xs if -1.5 <= x <= 1.62]
def band(lo, hi):
    return loft([(x, [(-2, gh(x) - hi), (2, gh(x) - hi), (2, gh(x) - lo), (-2, gh(x) - lo)]) for x in xs])
cavite = loft([(x, [(-(hw(x) - 0.17), gh(x) - 0.2), (hw(x) - 0.17, gh(x) - 0.2), (hw(x) - 0.17, gh(x) + 0.6), (-(hw(x) - 0.17), gh(x) + 0.6)]) for x in inner])
pont = loft([(x, [(-(hw(x) - 0.16), gh(x) - 0.215), (hw(x) - 0.16, gh(x) - 0.215), (hw(x) - 0.16, gh(x) - 0.195), (-(hw(x) - 0.16), gh(x) - 0.195)]) for x in inner])
out = []
o = out.append
o("# Navire-jouet de Maelstrom, Z vers le haut, proue vers +X. Généré par gen.py (mêmes courbes que ToyModels).")
o("_h = " + hull)
o("_cav = " + cavite)
o("_ruban = " + band(0.08, 0.42))
o("_bas = box(5, 3, 0.5, at=(0, 0, -0.2))")
o("coque = _h | cut(_cav) | cut(_ruban) | cut(_bas) | mat(\"bois\", color=(0.48,0.29,0.16))")
o("carene = _h | intersect(_bas) | mat(\"carene\", color=(0.35,0.21,0.12))")
o("liseret = " + big + " | intersect(_ruban) | cut(_cav) | mat(\"joueur\", color=(0.8,0.25,0.2))")
o("_ceinte = " + band(0.44, 0.5))
o("ceintes = " + loft([(x, section(x, 0.04)) for x in xs]) + " | intersect(_ceinte) | cut(_cav) | mat(\"bois_fonce\", color=(0.3,0.18,0.1))")
o("_pl = " + band(-0.03, 0.08))
o("plat_bord = " + loft([(x, section(x, 0.012)) for x in xs]) + " | intersect(_pl) | cut(_cav) | mat(\"bois_clair\", color=(0.65,0.43,0.27))")
o("pont = " + pont + " | cut([box(4, 0.012, 0.05, at=(0, y, " + f(0.0) + ")) | move(0, 0, 0) for y in [-0.45, -0.3, -0.15, 0, 0.15, 0.3, 0.45]]) | mat(\"bois_fonce\", color=(0.3,0.18,0.1))")
# Château arrière, toit couleur du joueur, garde-corps, fenêtres de poupe dorées
o("chateau = box(0.95, 1.5, 0.44, at=(-1.0, 0, 0.62)) | bevel(all, 0.05) | mat(\"bois\", color=(0.48,0.29,0.16))")
o("toit = box(1.02, 1.6, 0.08, at=(-1.0, 0, 0.84)) | bevel(all, 0.025) | mat(\"joueur\", color=(0.8,0.25,0.2))")
posts = []
for i in range(5):
    x = -1.45 + i * 0.225
    for s in (-1, 1): posts.append((x, s * 0.74))
for y in (-0.37, 0, 0.37): posts.append((-1.45, y))
o("garde_corps = union([" + ",".join("cyl(0.025, 0.2, segs=8, at=(%s,%s,0.98))" % (f(x), f(y)) for x, y in posts) + "] + [box(0.05, 1.54, 0.04, at=(-1.45, 0, 1.09)), box(0.95, 0.05, 0.04, at=(-1.0, 0.74, 1.09)), box(0.95, 0.05, 0.04, at=(-1.0, -0.74, 1.09))]) | mat(\"bois_clair\", color=(0.65,0.43,0.27))")
o("fenetres = union([box(0.06, 0.28, 0.18, at=(-0.51, s*0.4, 0.62)) for s in [-1, 1]] + [box(0.06, 0.22, 0.16, at=(-1.49, y, 0.6)) | bevel(all, 0.02) for y in [-0.45, 0, 0.45]]) | mat(\"jaune\", color=(0.95,0.76,0.3), emissive=(0.4,0.25,0.05))")
o("lanterne = union([cone(0.09, 0.11, 0.24, segs=6, at=(-1.55, 0, 1.0)), cone(0.13, 0.03, 0.12, segs=6, at=(-1.55, 0, 1.18)), cyl(0.03, 0.1, segs=6, at=(-1.55, 0, 0.84))]) | mat(\"or\", color=(1.0,0.78,0.3), metallic=0.7, roughness=0.3)")
# Canons : 3 par flanc, profil tourné (bouton de culasse, renfort, bourrelet de bouche), anneau doré
prof = "[(0,-0.06),(0.06,-0.06),(0.07,-0.02),(0.05,0.0),(0.05,0.02),(0.2,0.03),(0.21,0.12),(0.17,0.16),(0.15,0.5),(0.18,0.53),(0.18,0.62),(0.1,0.62),(0.1,0.56),(0,0.56)]"
o("def _canon(x, s) = revolve(" + prof + ", segs=16) | rot(-90*s, 0, 0) | move(x, 0, 0.5)")
cans = []
for s in (1, -1):
    for i in range(3):
        x = -0.45 + i * 0.55
        cans.append("_canon(%s, %d) | move(0, %s, 0)" % (f(x), s, f(s * (hw(x) - 0.12))))
o("canons = union([" + ",".join(cans) + "]) | mat(\"fer\", color=(0.17,0.18,0.2), metallic=0.8, roughness=0.35)")
rings = []
for s in (1, -1):
    for i in range(3):
        x = -0.45 + i * 0.55; y = s * (hw(x) - 0.12 + 0.1)
        rings.append("cyl(0.22, 0.06, segs=16, axis=y, at=(%s,%s,0.5))" % (f(x), f(y)))
o("anneaux = union([" + ",".join(rings) + "]) | mat(\"or\", color=(1.0,0.78,0.3), metallic=0.7, roughness=0.3)")
# Mât, hune, vergues, haubans
o("mat_ = cone(0.12, 0.09, 3.0, segs=10, at=(0.1, 0, 1.85)) | mat(\"bois_fonce\", color=(0.3,0.18,0.1))")
o("hune = cone(0.3, 0.36, 0.22, segs=10, at=(0.1, 0, 2.92)) | bevel(top_rim, 0.03) | mat(\"bois\", color=(0.48,0.29,0.16))")
o("vergues = union([box(0.11, 2.6, 0.11, at=(0.2, 0, 2.69)) | bevel(all, 0.03), box(0.09, 2.12, 0.09, at=(0.2, 0, 0.94)) | bevel(all, 0.025)]) | mat(\"bois_fonce\", color=(0.3,0.18,0.1))")
sh = []
for s in (1, -1):
    for dx in (-0.45, -0.15, 0.15):
        x = 0.1 + dx
        sh.append("tube([(0.1,%s,2.85),(%s,%s,%s)], r=0.018)" % (f(s * 0.3), f(x), f(s * (hw(x) - 0.02)), f(gh(x) + 0.02)))
o("haubans = union([" + ",".join(sh) + "]) | mat(\"corde\", color=(0.25,0.2,0.15))")
# Beaupré, figure de proue, ancres
o("beaupre = cone(0.08, 0.05, 1.15, segs=8, at=(0, 0, 0.575)) | rot(0, 57.5, 0) | move(1.75, 0, 0.85) | mat(\"bois_fonce\", color=(0.3,0.18,0.1))")
o("proue = union([icosphere(0.14, subdiv=2, at=(1.93, 0, 1.0)), cone(0.12, 0.05, 0.25, segs=10, at=(1.9, 0, 0.82)), torus(0.1, 0.03, at=(1.98, 0, 0.92), rot=(90,0,0))]) | mat(\"or\", color=(1.0,0.78,0.3), metallic=0.7, roughness=0.3)")
anc = []
for s in (1, -1):
    x = 1.25; y = s * (hw(x) + 0.03); z = gh(x) - 0.25
    anc.append("union([box(0.04, 0.04, 0.4, at=(%s,%s,%s)), box(0.22, 0.04, 0.04, at=(%s,%s,%s)), arc_tube(center=(0,0,0), rx=0.15, rz=0.13, start=180, end=360, r=0.025) | move(%s,%s,%s), torus(0.05, 0.015, at=(%s,%s,%s), rot=(90,0,0))])" % (f(x), f(y), f(z), f(x), f(y), f(z + 0.12), f(x), f(y), f(z - 0.07), f(x), f(y), f(z + 0.24)))
o("ancres = union([" + ",".join(anc) + "]) | mat(\"fer\", color=(0.17,0.18,0.2), metallic=0.8, roughness=0.35)")
# Écoutille et tonneaux sur le pont
o("ecoutille = box(0.42, 0.5, 0.08, at=(0.85, 0, " + f(gh(0.85) - 0.17) + ")) | bevel(top_rim, 0.02) | cut([box(0.03, 0.44, 0.05, at=(0.85 + d, 0, " + f(gh(0.85) - 0.12) + ")) for d in [-0.12, 0, 0.12]]) | mat(\"bois_clair\", color=(0.65,0.43,0.27))")
o("tonneaux = union([revolve([(0,0),(0.12,0),(0.14,0.11),(0.12,0.22),(0,0.22)], segs=12) | move(-0.35, s*0.42, " + f(gh(-0.35) - 0.2) + ") for s in [-1, 1]]) | mat(\"bois\", color=(0.48,0.29,0.16))")
open("navire.sculta", "w").write("\n".join(out) + "\n")
