// All dimensions are millimetres.
// Adjust parameters below before changing the model.
width = 52.6;
height = 2.4;
depth = 52.6;
clip_width = 12;
clip_thickness = 2;
strap_gap = 1.2;
device_thickness = 15.5;
wall_thickness = 3;
retainer_overlap = 0.9;
retainer_clearance = 0.1;
retainer_height = 1.2;
retainer_wall_thickness = 3;
retainer_angle = 32;
retainer_rotation = 45;
retainer_inset = 0.2;
rim_height = 2;
root_radius = 0.8;
strap_width = 10;
strap_width_clearance = 0;
$fn = 64;

module holder() {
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

    // Small internal fillet between the rear mounting plate and the rim.
    if (root_radius > 0) {
      translate([width / 2, depth / 2, 0])
        rotate_extrude()
          polygon(points = concat(
            [
              [width / 2 + 0.1, height - 0.1],
              [width / 2 - root_radius, height - 0.1]
            ],
            [
              for (angle = [-90 : 5 : 0])
                [width / 2 - root_radius + root_radius * cos(angle),
                 height + root_radius + root_radius * sin(angle)]
            ],
            [
              [width / 2 + 0.1, height + root_radius]
            ]
          ));
    }

    // Four flexible retaining fingers with beveled insertion lips.
    for (angle = [0, 90, 180, 270]) {
      translate([width / 2, depth / 2, 0])
        rotate([0, 0, angle + retainer_rotation - retainer_angle / 2])
          rotate_extrude(angle = retainer_angle)
            polygon(points = [
              [width / 2, height + rim_height - 0.4],
              [width / 2 + retainer_wall_thickness,
               height + rim_height - 0.4],
              [width / 2 + retainer_wall_thickness - retainer_inset,
               height + device_thickness + retainer_clearance
               + retainer_height],
              [width / 2 - retainer_inset,
               height + device_thickness + retainer_clearance
               + retainer_height],
              [width / 2 - retainer_overlap - retainer_inset,
               height + device_thickness + retainer_clearance + 0.4],
              [width / 2 - retainer_overlap - retainer_inset,
               height + device_thickness + retainer_clearance],
              [width / 2 - retainer_inset,
               height + device_thickness + retainer_clearance]
            ]);
    }

    // Integral rear clip, joined directly to the mounting plate.
    strap_clip();
  }
}

module strap_clip() {
  // Coordinates below describe the installed position.
  // The closed half-hexagon has 60-degree sides and a short roof bridge.
  inner_half = strap_width / 2 + strap_width_clearance;
  outer_half = inner_half + clip_thickness;
  inner_peak = strap_gap + inner_half * sqrt(3) / 2;
  outer_peak = strap_gap + outer_half * sqrt(3) / 2;

  translate([width / 2, depth / 2 + clip_width / 2, 0])
    mirror([0, 0, 1])
      rotate([90, 0, 0])
        linear_extrude(height = clip_width)
          difference() {
            // Both feet overlap the mounting plate.
            polygon(points = [
              [-outer_half, -0.2],
              [outer_half, -0.2],
              [outer_half, strap_gap],
              [outer_half / 2, outer_peak],
              [-outer_half / 2, outer_peak],
              [-outer_half, strap_gap]
            ]);

            // Strap passage, with the mounting plate forming its floor.
            polygon(points = [
              [-inner_half, -0.3],
              [inner_half, -0.3],
              [inner_half, strap_gap],
              [inner_half / 2, inner_peak],
              [-inner_half / 2, inner_peak],
              [-inner_half, strap_gap]
            ]);
          }
}

module model() {
  // Print the holder opening-down, with supports inside and the rear clip up.
  translate([0, depth,
             height + device_thickness + retainer_clearance + retainer_height])
    rotate([180, 0, 0])
      holder();
}

model();