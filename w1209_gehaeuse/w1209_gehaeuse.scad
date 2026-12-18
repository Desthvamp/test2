// =====================================================================
//  Frontgehäuse für W1209-Thermostatplatine (48 x 40 mm)
//  Frontplatte mit angesetzten Wänden, hinten offen.
//  Platine wird von hinten mit 3 Schrauben 3x10 in die Dome geschraubt
//  (unten rechts bleibt frei, dort läuft das Sensorkabel durch).
//  Befestigung: linke Wand nach hinten verlängert, 2 Löcher 3,5 mm waagrecht, 2 Keile.
//  Alle Maße in mm – markierte Werte an der echten Platine nachmessen!
// =====================================================================

part = "druck";   // "druck" (STL, Front nach unten) | "ansicht" | "explosion"

// ---------- Platine (NACHMESSEN!) -----------------------------------
pcb_x = 48;   pcb_y = 40;   pcb_t = 1.6;     // y = 0: Klemmleiste (unten)

// 3 freie Befestigungslöcher (unten rechts = Sensorkabel, kein Dom)
holes = [[3.5, pcb_y-3.5], [pcb_x-3.5, pcb_y-3.5], [3.5, 3.5]];

// Display
disp_cx = 23.5;  disp_cy = 34.5;   // Mitte
disp_w  = 23;    disp_d  = 10.5;   // sichtbare Fläche
disp_h  = 8;                       // Oberkante Display über Platine

// Relais (höchstes Bauteil)
relay_x0 = 6;    relay_x1 = 20;    // Grundfläche auf der Platine
relay_y0 = 1;    relay_y1 = 17;
relay_h  = 15.5;                   // Höhe über Platine

// Taster (nur Löcher zum Drücken mit Schraubendreher)
btn_pos  = [[12.5, 22], [24, 22], [35.5, 22]];
btn_hole = 4.5;

// Klemmleiste (nur für die Ansicht)
term_x0 = 17;  term_x1 = 42;

// ---------- Gehäuse -------------------------------------------------
wall      = 2;      // Wände oben/unten/rechts
wall_l    = 3;      // linke Wand (Befestigung)
plate_t   = 2;      // Frontplatte
skin      = 0.4;    // Restwandstärke über dem Relais
relay_gap = 0.3;    // Luft Relais <-> Restwand
relay_mrg = 0.5;    // seitliche Luft um das Relais in der Vertiefung
disp_gap  = 0.3;    // Luft Display <-> Lichtschacht
shaft_w   = 1.2;    // Wand des Lichtschachts
clr       = 0.6;    // Luft Platine <-> Wand
back_ext  = 3;      // Wände ragen so weit hinter die Platine (Schraubenköpfe)
corner_r  = 2.5;

// Fase am Displayfenster (Aufweitung an der Front je Seite)
fase_l  = 4;        // links
fase_r  = 1;        // rechts (dort sitzt der LED-Punkt)
fase_b  = 3;        // unten (Richtung Taster)
fase_t  = 1.5;      // oben (begrenzt durch die Wand)

// Dome für Schrauben 3x10 (von hinten durch die Platine)
dome_d   = 5;
pilot_d  = 2.5;     // Kernloch für 3 mm Blechschraube
pilot_l  = 9.5;

// Befestigung: linke Wand nach hinten verlängert, 2 waagrechte Löcher
// durch die Verlängerung, 2 Keile auf oberer/unterer Wand stützen sie ab
ext      = 10;      // Verlängerung hinter die Gehäusekante
mount_d  = 3.5;     // Schraubenlöcher
mount_y  = [0.25, 0.75];   // Lochpositionen als Anteil der Gehäusehöhe
keil_anteil = 2/3;  // Keillänge als Anteil der oberen/unteren Wand

// LED-Punkt rechts neben dem Display (rote LED leuchtet durch)
led_x    = 38;      // Position auf der Platine (NACHMESSEN)
led_y    = 37;
led_d    = 3;       // Durchmesser Leuchtpunkt
led_skin = 0.2;     // Restwand = 1 Lage
led_wall = 1.5;     // Wand des Lichtkanals (verdickt, damit nur der Punkt leuchtet)
led_h    = 1.5;     // Luft über der Platine (LED + Bauteile)

// Aussparung Türhalter an der unteren linken Ecke (Relaisseite)
tuer_b   = 4;       // Breite in X
tuer_t   = 4;       // Breite in Y
tuer_l   = 15;      // Tiefe ab Frontfläche
tuer_w   = 0.8;     // Wand, die die Aussparung zum Innenraum schließt

$fn = 48;

// ---------- abgeleitete Maße (Einbaulage: Front zeigt nach +Z) -------
in_x  = pcb_x + 2*clr;     in_y = pcb_y + 2*clr;
out_x = wall_l + in_x + wall;
out_y = wall + in_y + wall;
px = wall_l + clr;   py = wall + clr;          // Platinenursprung
pcb_z   = back_ext;                            // Platinenunterseite
pcb_top = pcb_z + pcb_t;
Z_F = pcb_top + relay_h + relay_gap + skin;    // Frontfläche
Z_P = Z_F - plate_t;                           // Unterseite Frontplatte
disp_z = pcb_top + disp_h + disp_gap;          // Unterkante Lichtschacht

module rbox(x, y, h, r) {
    hull() for (i=[r, x-r], j=[r, y-r]) translate([i, j, 0]) cylinder(r=r, h=h);
}
module rect_at(x0, y0, x1, y1, z, h=0.01) { translate([x0, y0, z]) cube([x1-x0, y1-y0, h]); }

// Display-Rechteck in Gehäusekoordinaten
dx0 = px+disp_cx-disp_w/2;  dx1 = px+disp_cx+disp_w/2;
dy0 = py+disp_cy-disp_d/2;  dy1 = py+disp_cy+disp_d/2;

module relay_clear() {
    rect_at(px+relay_x0-relay_mrg, py+relay_y0-relay_mrg,
            px+relay_x1+relay_mrg, py+relay_y1+relay_mrg, pcb_top, Z_F-skin-pcb_top);
}

module relay_body(m) {
    rect_at(px+relay_x0-m, py+relay_y0-m, px+relay_x1+m, py+relay_y1+m, pcb_top, 100);
}

module gehaeuse() {
    difference() {
        union() {
            // Schale: Frontplatte + Wände
            difference() {
                rbox(out_x, out_y, Z_F, corner_r);
                translate([wall_l, wall, -1]) rbox(in_x, in_y, Z_P+1, 0.6);
            }
            // Lichtschacht zum Display
            intersection() {
                hull() {
                    rect_at(dx0-shaft_w, dy0-shaft_w, dx1+shaft_w, dy1+shaft_w, disp_z);
                    rect_at(dx0-fase_l-shaft_w, dy0-fase_b-shaft_w,
                            dx1+fase_r+shaft_w, dy1+fase_t+shaft_w, Z_P);
                }
                rbox(out_x, out_y, Z_F, corner_r);
            }
            // Lichtkanal LED
            translate([px+led_x, py+led_y, pcb_top+led_h])
                cylinder(d=led_d+2*led_wall, h=Z_P-pcb_top-led_h+0.01);
            // Kasten um die Türhalter-Aussparung (schließt sie zum Innenraum)
            intersection() {
                translate([0, 0, Z_F-tuer_l-tuer_w]) cube([tuer_b+tuer_w, tuer_t+tuer_w, tuer_l+tuer_w]);
                rbox(out_x, out_y, Z_F, corner_r);
            }
            // Schraubdome
            for (h = holes) difference() {
                translate([px+h[0], py+h[1], pcb_top]) cylinder(d=dome_d, h=Z_P-pcb_top+0.01);
                relay_body(0.2);   // Dom nie ins Relais
            }
        }
        // Vertiefung für das Relais (0,4 mm Restwand), Dome bleiben stehen
        difference() {
            relay_clear();
            for (h = holes) difference() {
                translate([px+h[0], py+h[1], 0]) cylinder(d=dome_d, h=100);
                relay_body(0.2);
            }
        }
        // Displayfenster mit Fase
        hull() {
            rect_at(dx0, dy0, dx1, dy1, disp_z-1);
            rect_at(dx0-fase_l, dy0-fase_b, dx1+fase_r, dy1+fase_t, Z_F+0.01);
        }
        // Lichtkanal + Leuchtpunkt (vorne nur 1 Lage)
        translate([px+led_x, py+led_y, pcb_top]) cylinder(d=led_d, h=Z_F-led_skin-pcb_top);
        // Aussparung Türhalter
        translate([-1, -1, Z_F-tuer_l]) cube([tuer_b+1, tuer_t+1, tuer_l+1]);
        // Löcher Taster
        for (b = btn_pos) translate([px+b[0], py+b[1], 0]) cylinder(d=btn_hole, h=100);
        // Kernlöcher in den Domen
        for (h = holes) translate([px+h[0], py+h[1], pcb_top-1]) cylinder(d=pilot_d, h=pilot_l+1);
    }
}

module halter() {
    fz = -ext;
    difference() {
        intersection() {
        translate([0, 0, fz-1]) rbox(out_x, out_y, ext+2, corner_r);   // runde Ecken
        union() {
            // Wandverlängerung nach hinten
            translate([0, 0, fz]) cube([wall_l, out_y, ext+0.01]);
            // 2 Keile in der Ebene der oberen und unteren Wand
            for (y = [0, out_y-wall]) translate([0, y+wall, 0])
                rotate([90, 0, 0]) linear_extrude(wall)
                    polygon([[0, 0.01], [out_x*keil_anteil, 0.01], [wall_l, fz]]);
        }
        }
        // waagrechte Löcher durch die Verlängerung
        for (f = mount_y) translate([-1, out_y*f, fz/2]) rotate([0, 90, 0])
            cylinder(d=mount_d, h=wall_l+2);
    }
}

// ---------- Platinen-Dummy (nur Ansicht) ----------------------------
module pcb_dummy() {
    translate([px, py, pcb_z]) {
        color("green") difference() {
            cube([pcb_x, pcb_y, pcb_t]);
            for (h = concat(holes, [[pcb_x-3.5, 3.5]])) translate([h[0], h[1], -1]) cylinder(d=3, h=5);
        }
        color("dimgray") translate([disp_cx-disp_w/2-1, disp_cy-disp_d/2-1, pcb_t]) cube([disp_w+2, disp_d+2, disp_h]);
        color("black") translate([relay_x0, relay_y0, pcb_t]) cube([relay_x1-relay_x0, relay_y1-relay_y0, relay_h]);
        color("black") for (b=btn_pos) translate([b[0]-3, b[1]-3, pcb_t]) cube([6, 6, 5]);
        color("lightblue") translate([term_x0+1, 0, pcb_t]) cube([term_x1-term_x0-2, 7, 8]);
    }
}

module komplett() { gehaeuse(); halter(); }

if (part == "druck")          translate([0, out_y, Z_F]) rotate([180, 0, 0]) komplett();
else if (part == "ansicht")   { color("white") komplett(); pcb_dummy(); }
else if (part == "explosion") { color("white") translate([0, 0, 25]) komplett(); pcb_dummy(); }
