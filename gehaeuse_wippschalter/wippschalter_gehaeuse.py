"""
Gehäuse für 3 Wippschalter (Einbaubohrung Ø20 mm, Einbautiefe 30 mm)
=====================================================================

Montage: stehend, offene Seite flach an die (linke) Schrankwand.
Befestigung mit 2 langen Senkkopfschrauben, die durch das ganze Teil
gehen (Kopf auf der Außenseite, Spitze in die Schrankwand).

Grundriss (Draufsicht) ist ein Trapez:
  - lange Seite   = Schrankwand (offen)
  - Stirnseite    = Schalterfront, 30° gegen die Senkrechte zur Wand geneigt,
                    zeigt also schräg zur Schrankmitte / zum Betrachter
  - Rückseite     = gespiegelt ebenfalls 30° geneigt
  - kurze Seite   = Außenseite mit den Schraubenköpfen

Kanten: rundum verrundet, Schalterfront nur 0,3x45° gefast,
Wandseite (Druckbett) mit Elefantenfuß-Fase.

Koordinaten in Einbaulage: x = von der Wand weg, y = von vorne nach
hinten, z = nach oben. Gedruckt wird mit der offenen Wandseite auf dem
Druckbett (keine Stützen nötig; die Decke innen ist eine kurze Brücke).

Ausführen:  python3 wippschalter_gehaeuse.py   -> erzeugt die STL/STEP
"""
import math
import cadquery as cq

# ---------------- Parameter ----------------
ANZAHL      = 3
BOHRUNG     = 20.3    # 20 mm + Drucktoleranz
RASTER      = 28.0    # Abstand der Schalter (Mitte-Mitte, senkrecht)
EINBAUTIEFE = 30.0    # Tiefe des Schalters ab Frontfläche
BLENDE_R    = 12.5    # Radius des Schalterrahmens (Ø25) für Randabstand
SCHALTER_R  = 10.0    # Radius des Schalterkörpers hinter der Front

WINKEL      = 30.0    # Neigung der Schalterfront (und der Rückseite)
WAND        = 2.5     # Wandstärke rundum
FRONT       = 2.5     # Frontplatte (Klemmbereich der Schalter meist 1-3 mm)
RUNDUNG     = 2.0     # Radius der Außenkanten
FASE_FRONT  = 0.3     # Fase an der Schalterfront
ELEFANTENFUSS = 0.4   # Fase an der Druckbett-Seite (Wandseite)

SCHRAUBE    = 4.5     # Durchgang für 4-mm-Senkkopfschrauben
SENKKOPF    = 8.0     # Kopfdurchmesser (90° Senkung, 4er Senkkopf)
DOM_D       = 9.0     # Schraubendom
SCHRAUBE_RAND = 6.0   # Mitte Schraube bis Ober-/Unterkante

RAND_AUSSEN = 3.0     # Bohrungskante bis Außenkante der Schalterfront
MAX_H       = 100.0   # Gesamthöhe (Länge) des Gehäuses

# ---------------- abgeleitete Maße ----------------
a = math.radians(WINKEL)
t = (math.cos(a), math.sin(a))          # Richtung entlang der Front (von der Wand weg)
n = (math.sin(a), -math.cos(a))         # Normale der Front (nach außen)

# Position der Schalterbohrung auf der Front (Abstand ab Wandkante), so dass
# der Schalterkörper (Einbautiefe) die Schrankwand nicht berührt (2 mm Luft)
d_min = (2.0 + EINBAUTIEFE * math.sin(a) + SCHALTER_R * math.cos(a)) / math.cos(a)
L_front = d_min + BLENDE_R + 3.5        # Breite der Schalterfront (schräg gemessen)
# Schalter so weit wie möglich Richtung Außenseite (kleine Fläche) schieben
d_sch = L_front - BOHRUNG / 2 - RAND_AUSSEN
assert d_sch >= d_min
W = L_front * math.cos(a)               # Ausladung von der Wand
dy = W * math.tan(a)

# Rückseite: hinterster Punkt des Schalterkörpers + Luft + Wand
cx, cy = d_sch * t[0] - EINBAUTIEFE * n[0], d_sch * t[1] - EINBAUTIEFE * n[1]
pts_hinten = [(cx + s * SCHALTER_R * t[0], cy + s * SCHALTER_R * t[1]) for s in (-1, 1)]
B = max(py + px * math.tan(a) for px, py in pts_hinten) + 3.0 + WAND / math.cos(a)
B = math.ceil(B)

# Höhe: Schraubendom unten, 3 Schalter, Schraubendom oben
H = MAX_H
z_dom_u = SCHRAUBE_RAND
z_dom_o = H - SCHRAUBE_RAND
z_sch = [H / 2 + (i - (ANZAHL - 1) / 2) * RASTER for i in range(ANZAHL)]
# Schalterkörper dürfen die Schraubendome nicht berühren
luft_dom = (z_sch[0] - SCHALTER_R) - (z_dom_u + DOM_D / 2)
assert luft_dom >= 1.0, f"zu wenig Platz zwischen Schalter und Schraubendom: {luft_dom:.2f}"
print(f"Luft Schalterkörper - Schraubendom: {luft_dom:.1f} mm")
y_dom = B / 2

print(f"Außenmaße: Ausladung {W:.1f} mm, Länge an der Wand {B:.1f} mm, Höhe {H:.1f} mm")
print(f"Schalterfront {L_front:.1f} mm breit, Außenseite {B - 2*dy:.1f} mm")


def trapez(off_front=0.0, off_back=0.0, x_aussen=None, x0=0.0):
    """Trapez-Grundriss; off_* verschiebt Front/Rückseite nach innen."""
    xa = W if x_aussen is None else x_aussen
    k = math.tan(a)
    f = off_front / math.cos(a)
    b = off_back / math.cos(a)
    return [(x0, x0 * k + f), (xa, xa * k + f), (xa, B - xa * k - b), (x0, B - x0 * k - b)]


def prisma(pts, z0, h):
    return cq.Workplane("XY").workplane(offset=z0).polyline(pts).close().extrude(h).val()


# ---- Außenkörper ----
body = prisma(trapez(), 0, H)

def auf_front(p, tol=1e-4):
    return abs(p.y - p.x * math.tan(a)) < tol

def auf_wand(p, tol=1e-4):
    return abs(p.x) < tol

# 1) Verrundung aller Kanten außer Wandseite und Schalterfront
rund = [e for e in body.Edges()
        if not (auf_wand(e.startPoint()) and auf_wand(e.endPoint()))
        and not (auf_front(e.startPoint()) and auf_front(e.endPoint()))]
body = body.fillet(RUNDUNG, rund)

# 2) Fase 0,3 an der Schalterfront (alle Frontkanten außer an der Wand)
fase = []
for e in body.Edges():
    s, en, m = e.startPoint(), e.endPoint(), e.Center()
    if auf_front(s, 1e-3) and auf_front(en, 1e-3) and auf_front(m, 1e-3):
        if not (auf_wand(s) and auf_wand(en)):
            fase.append(e)
body = body.chamfer(FASE_FRONT, None, fase)

# 3) Elefantenfuß: 45°-Fase am Außenrand der Wandseite (Druckbett)
e_ = ELEFANTENFUSS
schnitt = cq.Solid.makeBox(e_ + 1, 3 * B, H + 20, cq.Vector(-1, -B, -10))
# Keil-Werkzeug: Außenkontur bei x=0 um e_ nach innen versetzt, bei x=e_ volle Kontur
def kontur_x(xpos, inset):
    k = math.tan(a)
    # Front: y = x*k ; Rückseite: y = B - x*k ; unten z=0 ; oben z=H
    yf = xpos * k + inset / math.cos(a)
    yb = B - xpos * k - inset / math.cos(a)
    return cq.Wire.makePolygon([cq.Vector(xpos, yf, inset), cq.Vector(xpos, yb, inset),
                                cq.Vector(xpos, yb, H - inset), cq.Vector(xpos, yf, H - inset)], True)
keil = cq.Solid.makeLoft([kontur_x(-1, e_ + 1), kontur_x(e_, 0)])
body = body.cut(schnitt.cut(keil))

# ---- Innenraum (zur Wand offen) ----
innen = prisma(trapez(off_front=FRONT, off_back=WAND, x_aussen=W - WAND, x0=-1), WAND, H - 2 * WAND)
body = body.cut(innen)

# ---- Schraubendome: in die Ober-/Unterwand eingebunden ----
# Querschnitt = Kreis + 45°-Keil zur Wand hin (stützenfrei druckbar,
# auch wenn das Teil stehend gedruckt wird); durchgehend von der Wand bis außen.
def dom(zd, richtung):
    r = DOM_D / 2
    s45 = r * math.sqrt(0.5)
    z_wand = H - WAND / 2 if richtung > 0 else WAND / 2
    z_t = zd + richtung * s45
    h = abs(z_wand - z_t)
    profil = [(y_dom - s45, z_t), (y_dom + s45, z_t),
              (y_dom + s45 + h, z_wand), (y_dom - s45 - h, z_wand)]
    keil = (cq.Workplane("YZ").polyline(profil).close().extrude(W - 0.5).val())
    zyl = cq.Solid.makeCylinder(r, W - 0.5, cq.Vector(0, y_dom, zd), cq.Vector(1, 0, 0))
    return zyl.fuse(keil)

for zd, ri in ((z_dom_u, -1), (z_dom_o, +1)):
    body = body.fuse(dom(zd, ri))
body = body.clean()

# ---- Bohrungen ----
for zd in (z_dom_u, z_dom_o):
    loch = cq.Solid.makeCylinder(SCHRAUBE / 2, W + 2, cq.Vector(-1, y_dom, zd), cq.Vector(1, 0, 0))
    senk_h = (SENKKOPF + 0.4 - SCHRAUBE) / 2
    senk = cq.Solid.makeCone(SCHRAUBE / 2, SCHRAUBE / 2 + senk_h + 1,
                             senk_h + 1, cq.Vector(W - senk_h, y_dom, zd), cq.Vector(1, 0, 0))
    ef = cq.Solid.makeCone(SCHRAUBE / 2 + e_ + 1, SCHRAUBE / 2, e_ + 1,
                           cq.Vector(-1, y_dom, zd), cq.Vector(1, 0, 0))
    body = body.cut(loch).cut(senk).cut(ef)

for zs in z_sch:
    px, py = d_sch * t[0], d_sch * t[1]
    loch = cq.Solid.makeCylinder(BOHRUNG / 2, 20, cq.Vector(px + 10 * n[0], py + 10 * n[1], zs),
                                 cq.Vector(-n[0], -n[1], 0))
    body = body.cut(loch)

body = body.clean()
assert body.isValid()

# ---- Export ----
# Einbaulage (STEP) und druckfertig (STL: Wandseite nach unten aufs Druckbett)
cq.exporters.export(cq.Workplane().add(body), "wippschalter_gehaeuse.step")
druck = body.rotate(cq.Vector(0, 0, 0), cq.Vector(0, 1, 0), -90)   # x -> z
bb = druck.BoundingBox()
druck = druck.translate(cq.Vector(-bb.xmin, -bb.ymin, -bb.zmin))
cq.exporters.export(cq.Workplane().add(druck), "wippschalter_gehaeuse.stl",
                    tolerance=0.01, angularTolerance=0.1)
print("Volumen: %.1f cm³" % (body.Volume() / 1000))
