// =====================================================================
//  Gehäuse für W1209-Thermostatplatine (48 x 40 mm)
//  Unterteil + Deckel mit Displayfenster + 3 Tasterstößel
//  Alle Maße in mm. Bitte die markierten Werte an der echten Platine
//  nachmessen und hier anpassen.
// =====================================================================

part = "alle";   // "alle" | "unterteil" | "deckel" | "taster" | "explosion"

// ---------- Platine (NACHMESSEN!) -----------------------------------
pcb_x   = 48;      // Breite
pcb_y   = 40;      // Tiefe (Klemmleiste = vorne, y = 0)
pcb_t   = 1.6;     // Dicke

// Befestigungslöcher (Mittelpunkte, ab linker unterer Platinenecke)
holes = [[3.5, 3.5], [pcb_x-3.5, 3.5], [3.5, pcb_y-3.5], [pcb_x-3.5, pcb_y-3.5]];

// Display (7-Segment, 3-stellig)
disp_cx = 23.5;    // Mitte X
disp_cy = 34.5;    // Mitte Y
disp_w  = 23;      // sichtbare Breite
disp_d  = 10.5;    // sichtbare Höhe
disp_h  = 8;       // Oberkante Display über Platine

// Taster SET / + / -
btn_pos = [[12.5, 22], [24, 22], [35.5, 22]];
btn_h   = 5;       // Oberkante Tasterknopf über Platine

// Höchstes Bauteil (Relais)
relay_h = 15.5;

// Klemmleiste vorne (Kabelausgang) und Sensorstecker rechts
term_x0 = 17;  term_x1 = 42;      // Ausschnitt vorne, X-Bereich
sens_y  = 28;                     // Kabelschlitz rechte Wand, Y-Mitte
sens_w  = 4.5;                    // Breite Sensorschlitz

// ---------- Gehäuse -------------------------------------------------
wall      = 2;     // Wandstärke
floor_t   = 2;     // Bodenstärke
lid_t     = 2;     // Deckelstärke
clr       = 0.6;   // Luft Platine <-> Wand
fit       = 0.25;  // Spiel Deckelrand <-> Wand (bei zu stramm erhöhen)
standoff_h= 4;     // Abstandshalter unter der Platine
screw_d   = 2.5;   // Loch für M3-Blechschraube / M2.5
top_gap   = 1.5;   // Luft über dem Relais
corner_r  = 2.5;
ears      = true;  // Befestigungslaschen am Unterteil
lip_h     = 3;     // Höhe des Deckelrands
lip_t     = 1.5;

// Stößel
pl_d    = 4.6;     // Stößel-Durchmesser
pl_hole = 5.2;     // Loch im Deckel
pl_out  = 1.5;     // Überstand über Deckel
pl_col  = 7.4;     // Kragen-Durchmesser
pl_gap  = 0.3;     // Luft Stößel <-> Taster

$fn = 48;

// ---------- abgeleitete Maße ---------------------------------------
in_x  = pcb_x + 2*clr;
in_y  = pcb_y + 2*clr;
out_x = in_x + 2*wall;
out_y = in_y + 2*wall;
pcb_z = floor_t + standoff_h;          // Unterseite Platine
pcb_top = pcb_z + pcb_t;
box_h = pcb_top + relay_h + top_gap;   // Oberkante Unterteil = Deckelunterseite
px = wall + clr; py = wall + clr;      // Platinenursprung im Gehäuse

module rbox(x, y, h, r) {
    hull() for (i=[r, x-r], j=[r, y-r]) translate([i, j, 0]) cylinder(r=r, h=h);
}

// ===================== UNTERTEIL ====================================
module unterteil() {
    difference() {
        union() {
            rbox(out_x, out_y, box_h, corner_r);
            if (ears) for (sx=[0,1]) {
                translate([sx ? out_x : 0, out_y/2, 0])
                difference() {
                    hull() {
                        translate([sx ? 6 : -6, 0, 0]) cylinder(r=5, h=floor_t+1);
                        translate([sx ? -1 : 1, -7, 0]) cube([1, 14, floor_t+1]);
                    }
                    translate([sx ? 6 : -6, 0, -1]) cylinder(d=4.2, h=10);
                }
            }
        }
        // Innenraum
        translate([wall, wall, floor_t]) rbox(in_x, in_y, box_h, max(0.5, corner_r-wall));
        // Kabelausschnitt vorne (Klemmleiste), oben offen
        translate([px+term_x0, -1, pcb_top+1]) cube([term_x1-term_x0, wall+2, box_h]);
        // Sensorkabel rechte Wand, oben offen
        translate([out_x-wall-1, py+sens_y-sens_w/2, pcb_top]) cube([wall+2, sens_w, box_h]);
    }
    // Abstandshalter
    for (h = holes) translate([px+h[0], py+h[1], floor_t - 0.01])
        difference() {
            cylinder(d=6, h=standoff_h);
            cylinder(d=screw_d, h=standoff_h+1);
        }
}

// ===================== DECKEL =======================================
// gedruckt mit der Oberseite nach unten -> hier in Druckorientierung
lid_bottom_z = box_h;          // Deckelunterseite (Einbaulage)
disp_top_z   = pcb_top + disp_h;
btn_top_z    = pcb_top + btn_h;

module deckel_einbau() {   // in Einbaulage modelliert
    difference() {
        union() {
            translate([0, 0, lid_bottom_z]) rbox(out_x, out_y, lid_t, corner_r);
            // Rand, der in das Unterteil greift
            translate([wall+fit, wall+fit, lid_bottom_z-lip_h])
            difference() {
                rbox(in_x-2*fit, in_y-2*fit, lip_h+0.01, max(0.5, corner_r-wall));
                translate([lip_t, lip_t, -1])
                    rbox(in_x-2*fit-2*lip_t, in_y-2*fit-2*lip_t, lip_h+2, 0.5);
            }
            // Lichtschacht zum Display (verdeckt die Elektronik)
            sh = lid_bottom_z - (disp_top_z + 0.5);
            intersection() {
                translate([px+disp_cx-disp_w/2-1.2, py+disp_cy-disp_d/2-1.2, disp_top_z+0.5])
                    cube([disp_w+2.4, disp_d+2.4, sh+0.01]);
                translate([wall+fit, wall+fit, 0]) cube([in_x-2*fit, in_y-2*fit, 100]);
            }
            // Führungshülsen für Stößel
            for (b = btn_pos) translate([px+b[0], py+b[1], lid_bottom_z-5])
                cylinder(d=pl_hole+2.4, h=5.01);
        }
        // Displayfenster (oben leicht angefast)
        translate([px+disp_cx-disp_w/2, py+disp_cy-disp_d/2, 0])
            cube([disp_w, disp_d, 100]);
        translate([px+disp_cx, py+disp_cy, lid_bottom_z+lid_t-0.8])
            linear_extrude(0.81, scale=[(disp_w+1.6)/disp_w, (disp_d+1.6)/disp_d])
                square([disp_w, disp_d], center=true);
        // Stößellöcher
        for (b = btn_pos) translate([px+b[0], py+b[1], 0]) cylinder(d=pl_hole, h=100);
        // Beschriftung vertieft
        lbl = ["SET", "+", "-"];
        for (i=[0:2]) translate([px+btn_pos[i][0], py+btn_pos[i][1]-6.2, lid_bottom_z+lid_t-0.6])
            linear_extrude(1) text(lbl[i], size=3.5, halign="center", valign="center",
                                   font="Liberation Sans:style=Bold");
    }
}

module deckel() {   // Druckorientierung: Oberseite auf dem Druckbett
    translate([0, out_y, box_h+lid_t]) rotate([180, 0, 0]) deckel_einbau();
}

// ===================== STÖSSEL ======================================
pl_len = (lid_bottom_z + lid_t + pl_out) - (btn_top_z + pl_gap);
module stoessel() {
    cylinder(d=pl_col, h=1.5);                 // Kragen (sitzt unter der Hülse)
    cylinder(d=pl_d, h=pl_len);
}
module stoessel_einbau() {
    for (b = btn_pos) translate([px+b[0], py+b[1], btn_top_z+pl_gap]) stoessel();
}

// ===================== Platinen-Dummy (nur Ansicht) =================
module pcb_dummy() {
    translate([px, py, pcb_z]) {
        color("green") cube([pcb_x, pcb_y, pcb_t]);
        color("dimgray") translate([disp_cx-disp_w/2-1, disp_cy-disp_d/2-1, pcb_t]) cube([disp_w+2, disp_d+2, disp_h]);
        color("black") translate([3.5, 2, pcb_t]) cube([15, 19, relay_h]);
        color("black") for (b=btn_pos) translate([b[0]-3, b[1]-3, pcb_t]) cube([6, 6, btn_h]);
        color("lightblue") translate([term_x0+1, 0, pcb_t]) cube([term_x1-term_x0-2, 7, 8]);
    }
}

// ===================== Ausgabe ======================================
if (part == "unterteil") unterteil();
else if (part == "deckel") deckel();
else if (part == "taster") for (i=[0:2]) translate([i*10, 0, 0]) stoessel();
else if (part == "explosion") {
    color("white") unterteil();
    pcb_dummy();
    color("orange") translate([0,0,25]) stoessel_einbau();
    color("lightgray") translate([0,0,40]) deckel_einbau();
}
else { // alle Teile druckfertig nebeneinander
    unterteil();
    translate([out_x + 20, 0, 0]) deckel();
    translate([0, -15, 0]) for (i=[0:2]) translate([6+i*10, 0, 0]) stoessel();
}
