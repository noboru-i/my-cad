// All dimensions are millimetres.
// Adjust parameters below before changing the model.
width = 52.6;
height = 2.4;
depth = 52.6;
corner_radius = 3;
clip_width = 12;
clip_thickness = 2;
clip_length = 34;
clip_root = 6;
strap_gap = 1.2;
tip_grip = 0.4;
device_thickness = 15.5;
wall_thickness = 1.6;
retainer_overlap = 0.6;
retainer_clearance = 0.3;
retainer_height = 1.2;
retainer_angle = 32;
retainer_rotation = 45;
rim_height = 2;
$fn = 64;

module model() {
  union() {
    // Rear mounting plate; the device rests on z = height.
    translate([width / 2, depth / 2, 0])
      cylinder(d = width + 2 * wall_thickness, h = height);

    // Low surrounding rim leaves the upper sides accessible.
    translate([width / 2, depth / 2, height - 0.2])
      difference() {
        cylinder(d = width + 2 * wall_thickness,
                 h = rim_height + 0.2);
        translate([0, 0, -0.1])
          cylinder(d = width, h = rim_height + 0.4);
      }

    // Four flexible retaining fingers with beveled insertion lips.
    for (angle = [0, 90, 180, 270]) {
      translate([width / 2, depth / 2, 0])
        rotate([0, 0, angle + retainer_rotation - retainer_angle / 2])
          rotate_extrude(angle = retainer_angle)
            polygon(points = [
              [width / 2, height + rim_height - 0.4],
              [width / 2 + wall_thickness,
               height + rim_height - 0.4],
              [width / 2 + wall_thickness,
               height + device_thickness + retainer_clearance
               + retainer_height],
              [width / 2,
               height + device_thickness + retainer_clearance
               + retainer_height],
              [width / 2 - retainer_overlap,
               height + device_thickness + retainer_clearance + 0.4],
              [width / 2 - retainer_overlap,
               height + device_thickness + retainer_clearance],
              [width / 2,
               height + device_thickness + retainer_clearance]
            ]);
    }

    // Place the strap clip behind the rear mounting plate.
    translate([0, 0, height])
      mirror([0, 0, 1])
        union() {
          // Fixed end, with a sloping transition into the mounting plate.
          hull() {
            translate([(width - clip_width) / 2,
                       depth - clip_root, height - 0.2])
              cube([clip_width, clip_root - corner_radius,
                    strap_gap + clip_thickness + 0.2]);
            translate([(width - clip_width) / 2,
                       depth - clip_root - 2, height - 0.2])
              cube([clip_width, clip_root + 2 - corner_radius, 0.4]);
          }

          // Spring leaf: fixed at the top, open at the bottom.
          hull() {
            for (x = [(width - clip_width) / 2 + 2,
                      (width + clip_width) / 2 - 2]) {
              for (y = [depth - clip_length + 2,
                        depth - corner_radius - 2]) {
                translate([x, y, height + strap_gap])
                  cylinder(r = 2, h = clip_thickness);
              }
            }
          }

          // Rounded retention rib, leaving an insertion lead-in at the tip.
          translate([(width - clip_width) / 2 + 2,
                     depth - clip_length + 3,
                     height + strap_gap + 0.2])
            rotate([0, 90, 0])
              cylinder(r = tip_grip + 0.2, h = clip_width - 4);
        }
  }
}

model();