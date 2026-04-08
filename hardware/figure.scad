// USB-Clawd Figure
// Blocky humanoid robot in the style of the original USB-Clawd
// Mounts on top of the push-rod platform peg
//
// Print settings:
//   Layer height : 0.15mm (for better face detail)
//   Infill       : 40%
//   Supports     : None
//   Material     : PLA — orange (Hatchbox / eSun orange recommended)

$fn = 32;

// ── Parameters ───────────────────────────────────────────────────────────────
// Overall scale — increase/decrease uniformly
scale_f = 1.0;

// Body
body_w  = 14;
body_d  = 10;
body_h  = 12;

// Head
head_w  = 12;
head_d  = 9;
head_h  = 10;
neck_gap = 1;    // gap between head and body (stylized, no actual neck)

// Eyes (recessed dots)
eye_d    = 2.8;
eye_depth = 0.8;
eye_y    = head_d/2 + 0.1;  // front face
eye_z    = head_h * 0.55;    // upper half of head
eye_x_off = head_w * 0.22;

// Arms
arm_w = 5;
arm_d = 5;
arm_h = 9;
arm_x_off = (body_w + arm_w) / 2;
arm_z_off = body_h * 0.15;  // arms start near top of body

// Legs
leg_w = 5.5;
leg_d = 5.5;
leg_h = 8;
leg_x_off = body_w * 0.22;
leg_z_off = -leg_h;         // hang below body

// Mount socket (receives push-rod peg, 4mm peg → 4.3mm hole)
socket_d = 4.3;
socket_h = 5;

// ── Helpers ──────────────────────────────────────────────────────────────────
module rounded_box(w, d, h, r=1.5) {
    hull()
    for (sx = [-1, 1]) for (sy = [-1, 1])
        translate([sx*(w/2-r), sy*(d/2-r), 0])
            cylinder(r=r, h=h);
}

// ── Parts ────────────────────────────────────────────────────────────────────
module body() {
    rounded_box(body_w, body_d, body_h);
}

module head() {
    translate([0, 0, body_h + neck_gap])
        difference() {
            rounded_box(head_w, head_d, head_h);
            // Left eye
            translate([-eye_x_off, eye_y, eye_z])
                rotate([90, 0, 0]) cylinder(d=eye_d, h=eye_depth + 1);
            // Right eye
            translate([ eye_x_off, eye_y, eye_z])
                rotate([90, 0, 0]) cylinder(d=eye_d, h=eye_depth + 1);
        }
}

module arms() {
    for (sx = [-1, 1])
        translate([sx * arm_x_off, 0, body_h - arm_z_off - arm_h])
            rounded_box(arm_w, arm_d, arm_h, r=1);
}

module legs() {
    for (sx = [-1, 1])
        translate([sx * leg_x_off, 0, leg_z_off])
            rounded_box(leg_w, leg_d, leg_h, r=1);
}

module mount_socket() {
    // Centered under body, receives push-rod peg
    translate([0, 0, -socket_h])
        cylinder(d=socket_d, h=socket_h + 1);
}

// ── Assembly ─────────────────────────────────────────────────────────────────
scale([scale_f, scale_f, scale_f])
difference() {
    union() {
        legs();
        body();
        arms();
        head();
    }
    mount_socket();
}
