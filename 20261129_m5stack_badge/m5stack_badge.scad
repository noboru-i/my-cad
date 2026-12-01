// All dimensions are millimetres.
// Adjust parameters below before changing the model.
width = 52.6;
height = 9.2;
depth = 52.6;
corner_radius = 3;
clip_width = 12;
clip_thickness = 2;
clip_length = 34;
clip_root = 14;
strap_gap = 1.2;
tip_grip = 0.4;
device_thickness = 15.5;
wall_thickness = 1.6;
retainer_overlap = 0.6;
retainer_clearance = 0.1;
retainer_height = 1.2;
retainer_angle = 32;
retainer_rotation = 45;
rim_height = 2;
slide_width = 10;
slide_depth = 2.4;
slide_clearance = 0.25;
bridge_span = 6;
bridge_rise = (slide_width + 2 * slide_depth - bridge_span) / 2;
latch_width = 4;
latch_length = 10;
latch_thickness = 1;
latch_rise = 0.8;
latch_slot = 0.6;
print_spacing = 8;
$fn = 64;

module holder() {
  difference() {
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
    }

    // Rear dovetail channel; 45-degree roof sides limit the bridge span.
    translate([width / 2, depth + wall_thickness + 1, 0])
      rotate([90, 0, 0])
        linear_extrude(height = wall_thickness + 1 + clip_root + 2)
          polygon(points = [
            [-slide_width / 2, -0.1],
            [slide_width / 2, -0.1],
            [slide_width / 2, 0],
            [slide_width / 2 + slide_depth, slide_depth],
            [bridge_span / 2, slide_depth + bridge_rise],
            [-bridge_span / 2, slide_depth + bridge_rise],
            [-slide_width / 2 - slide_depth, slide_depth],
            [-slide_width / 2, 0]
          ]);

    // Blind latch pocket; its upper wall remains below the device.
    translate([(width - latch_width) / 2 - latch_slot / 2,
               depth - clip_root - 2 + slide_clearance + 0.2,
               slide_depth + bridge_rise - 0.1])
      cube([latch_width + latch_slot, 3.2, latch_rise + 0.2]);
  }
}

module strap_clip() {
  // Coordinates below describe the installed position.
  difference() {
    union() {
      // Dovetail tongue; clearance also leaves room above its top.
      translate([width / 2,
                 depth - clip_root - 2 + slide_clearance + clip_root, 0])
        rotate([90, 0, 0])
          linear_extrude(height = clip_root)
            polygon(points = [
              [-slide_width / 2 + slide_clearance, 0],
              [slide_width / 2 - slide_clearance, 0],
              [slide_width / 2 + slide_depth - 2 * slide_clearance,
               slide_depth - slide_clearance],
              [bridge_span / 2 - 2 * slide_clearance,
               slide_depth + bridge_rise - slide_clearance],
              [-bridge_span / 2 + 2 * slide_clearance,
               slide_depth + bridge_rise - slide_clearance],
              [-slide_width / 2 - slide_depth + 2 * slide_clearance,
               slide_depth - slide_clearance]
            ]);

      // Root joins the tongue to the leaf while leaving a strap gap.
      translate([(width - slide_width) / 2 + slide_clearance,
                 depth - clip_root - 2 + slide_clearance,
                 -strap_gap - 0.2])
        cube([slide_width - 2 * slide_clearance,
              clip_root, strap_gap + 0.4]);

      // Spring leaf: fixed at the top, open at the bottom.
      hull() {
        for (x = [(width - clip_width) / 2 + 2,
                  (width + clip_width) / 2 - 2]) {
          for (y = [depth - clip_length + 2,
                    depth - corner_radius - 2]) {
            translate([x, y, -strap_gap - clip_thickness])
              cylinder(r = 2, h = clip_thickness);
          }
        }
      }

      // Rounded retention rib, leaving an insertion lead-in at the tip.
      translate([(width - clip_width) / 2 + 2,
                 depth - clip_length + 3,
                 -strap_gap - 0.2])
        rotate([0, 90, 0])
          cylinder(r = tip_grip + 0.2, h = clip_width - 4);

      // Insertion ramp faces the closed end; the rear face locks in place.
      translate([(width - latch_width) / 2,
                 depth - clip_root - 2 + slide_clearance, 0])
        rotate([90, 0, 90])
          linear_extrude(height = latch_width)
            polygon(points = [
              [0.4, slide_depth + bridge_rise - slide_clearance - 0.1],
              [2.8, slide_depth + bridge_rise - slide_clearance - 0.1],
              [2.8, slide_depth + bridge_rise - slide_clearance + latch_rise],
              [1.6, slide_depth + bridge_rise - slide_clearance + latch_rise],
              [0.4, slide_depth + bridge_rise - slide_clearance]
            ]);
    }

    // Side slots leave a cantilever attached at the rear of the tongue.
    for (x = [(width - latch_width) / 2 - latch_slot,
              (width + latch_width) / 2]) {
      translate([x,
                 depth - clip_root - 2 + slide_clearance - 0.1,
                 -0.2])
        cube([latch_slot, latch_length + 0.1,
              slide_depth + bridge_rise + latch_rise + 0.4]);
    }

    // Relief below the cantilever allows it to flex during insertion.
    translate([(width - latch_width) / 2 - 0.01,
               depth - clip_root - 2 + slide_clearance - 0.1,
               -0.2])
      cube([latch_width + 0.02, latch_length + 0.1,
            slide_depth + bridge_rise - slide_clearance
            - latch_thickness + 0.2]);
  }
}

module model() {
  // Print both parts separately with their flat outer faces on the bed.
  holder();
  translate([width + 2 * wall_thickness + print_spacing, 0,
             strap_gap + clip_thickness])
    strap_clip();
}

model();