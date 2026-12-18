// Gehäuse für 3 Wippschalter (Einbaubohrung Ø20 mm, Einbautiefe 30 mm)
// Montage: Rückplatte flach an die linke Schrankwand, 2 Senkkopfschrauben.
// Die Schalterfront ist um "winkel" gegen die Wand verdreht (Richtung Schranköffnung).
//
// Koordinaten (Einbaulage): x = von der Wand in den Schrank hinein,
// y = von vorne (Schranköffnung) nach hinten, z = nach oben.
// Unterseite ist offen (Kabeleinführung, druckt ohne Stützmaterial).

/* [Schalter] */
anzahl        = 3;
bohrung       = 20.3;   // 20 mm + Toleranz für 3D-Druck
abstand       = 28;     // Mitte-Mitte der Bohrungen
rand          = 16;     // Mitte äußere Bohrung bis Frontende
einbautiefe   = 30;     // Tiefe hinter der Frontplatte
luft          = 5;      // zusätzlicher Freiraum hinter dem Schalter

/* [Gehäuse] */
winkel        = 30;     // Verdrehung der Front gegenüber der Wand
hoehe         = 40;
wand          = 2.5;    // Seitenwände / Deckel
front         = 2.5;    // Frontplatte (Schalter-Klemmbereich meist 1-3 mm)
rueckplatte   = 4;

/* [Befestigung] */
lasche        = 20;     // Länge der Schraublaschen vorne/hinten
lasche_dicke  = 5;
schraube      = 4.5;    // Durchgang für 4-mm-Schrauben
senkkopf      = 9;      // Senkkopf-Ø

druckausrichtung = true; // true: auf den Deckel gedreht (druckfertig)

$fn = 96;

L  = 2*rand + (anzahl-1)*abstand;          // Länge der Frontplatte
s  = sin(winkel); c = cos(winkel);
// x-Position der Front an ihrem vorderen Ende, so dass der Schalter
// mit Einbautiefe + Luft nicht an die Rückplatte stößt
X0 = rueckplatte + luft + einbautiefe*c + bohrung/2*s - rand*s;
Y1 = L*c;                                   // Gesamttiefe des Körpers in y

module profil() {
    polygon([[0,0],[X0,0],[X0+L*s, Y1],[0,Y1]]);
}

module koerper() {
    difference() {
        union() {
            linear_extrude(hoehe) profil();
            // Schraublaschen
            translate([0,-lasche,0])  cube([lasche_dicke, Y1+2*lasche, hoehe]);
        }
        // Hohlraum (unten offen)
        translate([0,0,-1])
        linear_extrude(hoehe - wand + 1)
            intersection() {
                offset(delta=-wand) profil();
                translate([rueckplatte, -1]) square([500, 500]);
            }
        // Schalterbohrungen
        for (i=[0:anzahl-1]) {
            d = rand + i*abstand;
            translate([X0 + d*s, d*c, hoehe/2])
                rotate([0, 90, -winkel]) cylinder(d=bohrung, h=20, center=true);
        }
        // Schraublöcher mit Senkung (Kopf auf der Schrankseite)
        for (y=[-lasche/2, Y1+lasche/2])
            translate([0, y, hoehe/2]) rotate([0,90,0]) {
                translate([0,0,-1]) cylinder(d=schraube, h=lasche_dicke+2);
                translate([0,0,lasche_dicke-(senkkopf-schraube)/2])
                    cylinder(d1=schraube, d2=senkkopf, h=(senkkopf-schraube)/2+0.01);
            }
    }
}

if (druckausrichtung)
    translate([0,0,hoehe]) rotate([180,0,0]) koerper();
else
    koerper();
