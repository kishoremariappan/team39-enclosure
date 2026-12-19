// Team 39 - 3D enclosure model v2
// Built from: hand sketch (round top view, side view with DC jack)
// and the dimension table (155 x 135 x 40 mm, 3 mm walls).
// Open in OpenSCAD: F5 = preview, F6 = render, File > Export > STL to print.
// Lid is shown beside the body so both can be printed.

part = "both";        // "body", "lid", or "both"

// ---------- SIZE (mm) ----------
ext_len = 155;        // external length (x)
ext_wid = 135;        // external width  (y)
ext_h   = 40;         // external height
wall    = 3;
floor_t = 3;
lid_t   = 3;

lid_z = ext_h - lid_t;          // lid sits on top of the body
body_h = lid_z;                 // body height

// Rounded/oval outline (matches the round sketch)
a_out = ext_len / 2;            // 77.5
b_out = ext_wid / 2;            // 67.5
a_in  = a_out - wall;           // 74.5
b_in  = b_out - wall;           // 64.5

module oval(a, b, h) {
    scale([a, b, 1]) cylinder(r = 1, h = h, $fn = 160);
}

// ---------- BODY (bottom tray) ----------
module body() {
    difference() {
        oval(a_out, b_out, body_h);

        // hollow inside
        translate([0, 0, floor_t])
            oval(a_in, b_in, body_h);

        // DC barrel jack hole in the back wall
        translate([0, b_out - 1, 12])
            rotate([90, 0, 0]) cylinder(d = 12, h = 10, center = true, $fn = 40);

        // Glyph USB-C access on the left wall
        translate([-a_out, 0, 10])
            cube([10, 12, 6], center = true);

        // MicroSD access slot on the right wall
        translate([a_out, -30, 10])
            cube([10, 14, 3], center = true);

        // Ventilation slots in the floor (4 slots, 15 mm long, 6 mm spacing)
        for (i = [-2 : 1])
            translate([i * 6 - 1.5, -7.5, -1])
                cube([3, 15, floor_t + 2]);
    }

    // PCB standoffs: 4 x (7 mm dia, 5 mm high, M3 hole 3.2 mm)
    for (x = [-50, 50], y = [-40, 40])
        translate([x, y, floor_t])
            difference() {
                cylinder(d = 7, h = 5, $fn = 40);
                cylinder(d = 3.2, h = 6, $fn = 24);
            }
}

// ---------- LID (top cover with openings) ----------
module lid() {
    difference() {
        oval(a_out, b_out, lid_t);

        // RFID scanning panel 64 x 44 mm
        translate([0, -10, -1])
            cube([64, 44, lid_t + 2], center = false);

        // OLED viewing window 24 x 14 mm
        translate([-12, 13, -1])
            cube([24, 14, lid_t + 2], center = false);

        // Store and Production buttons (6 mm placeholder, measure yours)
        for (x = [-35, -18])
            translate([x, -45, -1])
                cylinder(d = 6, h = lid_t + 2, $fn = 32);

        // Green and red LED holes (5.2 mm)
        for (x = [10, 25])
            translate([x, -50, -1])
                cylinder(d = 5.2, h = lid_t + 2, $fn = 32);

        // IR sensor openings 34 x 16 mm (three, facing down, left edge)
        for (y = [-30, -10, 10])
            translate([-45 - 17, y - 8, -1])
                cube([34, 16, lid_t + 2]);

        // Ultrasonic openings 22 x 40 mm (upper-right and lower-right)
        for (y = [28, -25])
            translate([40 - 11, y - 20, -1])
                cube([22, 40, lid_t + 2]);

        // Lid screw holes (M3, 3.2 mm) at the standoff positions
        for (x = [-50, 50], y = [-40, 40])
            translate([x, y, -1])
                cylinder(d = 3.2, h = lid_t + 2, $fn = 24);
    }
}

// ---------- OUTPUT ----------
if (part == "body") body();
else if (part == "lid") lid();
else {
    body();
    translate([ext_len + 20, 0, 0]) lid();
}
