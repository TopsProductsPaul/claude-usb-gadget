// USB-Clawd Enclosure
// Fits: Seeed XIAO RP2040 + SG90 servo
// Mechanism: servo crank -> vertical push-rod -> figure bounces
//
// Print settings:
//   Layer height : 0.2mm
//   Infill       : 20%
//   Supports     : None needed (design is self-supporting)
//   Material     : PLA or PETG

$fn = 48;

// ── Tolerances ──────────────────────────────────────────────────────────────
tol = 0.3;   // press-fit clearance

// ── Box ─────────────────────────────────────────────────────────────────────
wall  = 2.5;
floor = 3.0;
box_w = 44;   // left-right
box_d = 34;   // front-back
box_h = 65;   // height

// ── XIAO RP2040 ─────────────────────────────────────────────────────────────
xiao_w       = 21 + tol;
xiao_d       = 17.5 + tol;
xiao_total_h = 5;      // PCB + tallest component
xiao_usbc_w  = 9.5;   // slot width for USB-C port
xiao_usbc_h  = 4.5;   // slot height for USB-C port
xiao_z       = floor; // XIAO sits on the floor

// ── SG90 Servo ──────────────────────────────────────────────────────────────
sv_w      = 22.8 + tol;  // body width (axis of shaft)
sv_d      = 12.5 + tol;  // body depth
sv_h      = 22.7;        // body height below ears
sv_ear_w  = 32.5 + tol;  // total width including ears
sv_ear_h  = 2.5;         // ear thickness
sv_shaft_above_ear = 3;  // shaft protrudes this far above ears
// servo sits with ears resting on a ledge, centered in box
sv_z = xiao_z + xiao_total_h + 6; // gap above XIAO board

// ── Push-rod & guide ────────────────────────────────────────────────────────
rod_d      = 4.2;   // push-rod diameter (rod prints at 4mm, guide adds 0.2mm)
rod_slot_x = 7;     // oval slot half-width (accommodates crank lateral swing)
rod_cx     = 0;     // rod centered L-R
rod_cy     = 0;     // rod centered F-B

// ── Derived ─────────────────────────────────────────────────────────────────
inner_w  = box_w - 2*wall;
inner_d  = box_d - 2*wall;
inner_h  = box_h - floor;
sv_top_z = sv_z + sv_h + sv_ear_h; // top of servo body (where shaft starts)

// ════════════════════════════════════════════════════════════════════════════
// MAIN BODY
// ════════════════════════════════════════════════════════════════════════════
module body_shell() {
    difference() {
        // Outer shell
        cube([box_w, box_d, box_h], center=true);

        // Hollow interior
        translate([0, 0, floor/2])
            cube([inner_w, inner_d, inner_h + 1], center=true);

        // USB-C port slot — front face, bottom-center
        translate([0, box_d/2, -box_h/2 + floor/2 + xiao_z + xiao_usbc_h/2])
            cube([xiao_usbc_w, wall*3, xiao_usbc_h], center=true);

        // Push-rod guide hole — top face (oval slot)
        translate([rod_cx, rod_cy, box_h/2 - 0.5])
            hull() {
                translate([-rod_slot_x/2, 0, 0]) cylinder(d=rod_d, h=floor+2, center=true);
                translate([ rod_slot_x/2, 0, 0]) cylinder(d=rod_d, h=floor+2, center=true);
            }

        // Wire exit notch — back wall, mid height (optional, for servo wire)
        translate([0, -box_d/2, 0])
            cube([8, wall*3, 5], center=true);
    }
}

// XIAO board slot — slides in from front, rests on internal ledge
module xiao_slot() {
    // Board pocket
    translate([0, (inner_d - xiao_d)/2, -box_h/2 + xiao_z + xiao_total_h/2])
        cube([xiao_w, xiao_d, xiao_total_h + 1], center=true);
}

// Servo press-fit bay
// Ears rest on a ledge; body hangs below; shaft points up
module servo_bay() {
    // Body cutout
    translate([0, 0, -box_h/2 + sv_z + sv_h/2])
        cube([sv_d, sv_w, sv_h + 1], center=true);  // note: servo rotated 90° so wire exits back
    // Ear cutout
    translate([0, 0, -box_h/2 + sv_z + sv_h + sv_ear_h/2])
        cube([sv_d, sv_ear_w, sv_ear_h + 0.5], center=true);
    // Shaft clearance (above ears up to top)
    shaft_clearance_h = box_h/2 - (-box_h/2 + sv_z + sv_h + sv_ear_h);
    translate([0, 0, -box_h/2 + sv_z + sv_h + sv_ear_h + shaft_clearance_h/2])
        cylinder(d=10, h=shaft_clearance_h + 1, center=true);
}

// Internal ledge to support servo ears
module servo_ledge() {
    ledge_t = 2;
    ledge_w = (inner_w - sv_ear_w) / 2;  // ledge on each side
    translate([0, 0, -box_h/2 + sv_z + sv_h])
    union() {
        // Left ledge
        translate([-(sv_ear_w/2 + ledge_w/2), 0, ledge_t/2])
            cube([ledge_w, inner_d, ledge_t], center=true);
        // Right ledge
        translate([ (sv_ear_w/2 + ledge_w/2), 0, ledge_t/2])
            cube([ledge_w, inner_d, ledge_t], center=true);
    }
}

// Corner chamfers on top edge (cosmetic)
module top_chamfer() {
    c = 2;
    translate([0, 0, box_h/2 - c/2])
    difference() {
        cube([box_w + 1, box_d + 1, c + 1], center=true);
        cube([box_w - c*2, box_d - c*2, c*3], center=true);
        // bevel edges
        for (rx = [-1, 1]) for (ry = [-1, 1])
            translate([rx * (box_w/2 - c), ry * (box_d/2 - c), 0])
                cylinder(r=c, h=c*3, center=true);
    }
}

// ════════════════════════════════════════════════════════════════════════════
// CRANK  (prints separately, press-fits onto servo horn cross-shaft)
// ════════════════════════════════════════════════════════════════════════════
crank_r      = 13;   // arm length from shaft center to rod pin
crank_hub_d  = 6;    // hub diameter over servo shaft
crank_hub_h  = 7;    // hub height
crank_arm_w  = 4;    // arm width
crank_arm_h  = 3;    // arm thickness
crank_pin_d  = 4.2;  // pin that slots into push-rod bottom (rod has 4mm hole)

module crank() {
    union() {
        // Hub (goes over servo horn shaft)
        difference() {
            cylinder(d=crank_hub_d + 3, h=crank_hub_h);
            // Spline/cross hole — servo horn screw hole is 2mm
            cylinder(d=crank_hub_d, h=crank_hub_h + 1);
            // Flat cuts to grip horn cross-profile (adjust to your horn)
            for (a = [0, 90])
                rotate([0, 0, a])
                    cube([crank_hub_d + 4, 1.2, crank_hub_h + 2], center=true);
        }
        // Arm
        translate([crank_r/2, 0, crank_arm_h/2])
            cube([crank_r, crank_arm_w, crank_arm_h], center=true);
        // Pin at arm tip (connects to push-rod slot)
        translate([crank_r, 0, 0])
            cylinder(d=crank_pin_d, h=crank_arm_h + 4);
    }
}

// ════════════════════════════════════════════════════════════════════════════
// PUSH-ROD  (prints separately)
// 4mm diameter rod, bottom has slot for crank pin, top has platform socket
// ════════════════════════════════════════════════════════════════════════════
rod_length     = 30;  // adjust after measuring sv_top_z to box top
platform_d     = 22;  // platform disc diameter
platform_h     = 3;
rod_slot_depth = 6;   // how deep the crank pin slot goes

module pushrod() {
    union() {
        // Shaft
        cylinder(d=4, h=rod_length);
        // Crank-pin slot at bottom (horizontal slot for pin)
        translate([0, 0, rod_slot_depth/2])
        difference() {
            cylinder(d=4, h=rod_slot_depth, center=true);
            cube([crank_pin_d + tol, 20, rod_slot_depth + 1], center=true);
        }
        // Platform disc at top
        translate([0, 0, rod_length])
            cylinder(d=platform_d, h=platform_h);
        // Figure peg (figure has matching socket)
        translate([0, 0, rod_length + platform_h])
            cylinder(d=4, h=4);
    }
}

// ════════════════════════════════════════════════════════════════════════════
// RENDER — comment/uncomment what you want to export as STL
// ════════════════════════════════════════════════════════════════════════════
difference() {
    union() {
        body_shell();
        servo_ledge();
    }
    xiao_slot();
    servo_bay();
}

// Uncomment each to export as separate STL:
// translate([60, 0, crank_hub_h/2]) rotate([0,0,0]) crank();
// translate([0, 60, 0]) pushrod();
