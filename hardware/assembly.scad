// USB-Clawd — Full Assembly Preview
// Run this in OpenSCAD to see everything together (not for printing)

include <enclosure.scad>

// Push-rod (shown at mid-bounce position)
translate([0, 0, 10])  // 10 = sv_top_z above box floor approx
    color("white") pushrod();

// Figure on top of push-rod
rod_top_z = 10 + rod_length + platform_h;
translate([0, 0, rod_top_z - box_h/2 + 8])  // rough offset for preview
    color("#E87722")
    import("figure.scad");
