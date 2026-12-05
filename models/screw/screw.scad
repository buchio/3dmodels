$fn=100;

wall_size = .8;
blade_width = 7;
blade_length = 30;
spiral_height = 60;

thread_wall_size = 2;
straight_thread_height = 100;
corn_thread_height = 50;

nested_spiral_layers = 5;
nested_spiral_clearance = wall_size;
nested_spiral_wall = wall_size * 2;

module blade(wall) {
    x = blade_width;
    y = blade_length;
    
    difference() {
        hull() {
            r = x/2-wall;
            translate([0, y/2-x/2, 0]) circle(r);
            translate([0, -y/2+x/2, 0]) circle(r);
        }
        union() {
            r = y + wall/4;
            l = y + x*x/y -(wall/2);
            translate([l, 0, 0]) circle(r);
            translate([-l, 0, 0]) circle(r);
        }
    }
}

// Check blade
//blade(0);
//color("red") translate([0, 0, 1]) blade(wall_size);

 
module flower(wall) {
    blade(wall);
    rotate(60) blade(wall);
    rotate(120) blade(wall);
    if(wall == wall_size) {
        //circle(blade_width/2);
    } else {
        circle(blade_width/2);
    }
}

// Check flower
//color("blue") translate([0, 0, -1]) flower(-wall_size*2);
//flower(0);
//color("red") translate([0, 0, 1]) flower(wall_size);


module spiral(height, wall) {
    linear_extrude(height, twist=height/spiral_height * 360)
        flower(wall);
}

// Check spiral
//color("red") spiral(20, -wall_size*2);
//color("yellow") spiral(30, 0);
//color("green") spiral(40, wall_size);


module straight_external_thread(height = straight_thread_height) {
    spiral(height, wall_size);
}


module straight_internal_thread(height = straight_thread_height) {
    difference() {
        translate([0, 0, 0.01]) cylinder(height-0.02, r = blade_length / 2 + thread_wall_size);
        spiral(height, 0);
    }
}

//translate([0, blade_length, 0]) straight_external_thread();
//translate([blade_length, 0, 0]) straight_internal_thread();


module external_thread(height = straight_thread_height) {
    spiral(height, wall_size);
}

module spiral_internal_thread(height = straight_thread_height) {
    difference() {
        spiral(height, -wall_size*2);
        spiral(height, 0);
    }
}

module nested_spiral_profile(layer, clearance = nested_spiral_clearance, wall = nested_spiral_wall) {
    if (layer == 0) {
        offset(r = -clearance)
            flower(0);
    } else {
        r_in = (layer - 1) * (wall + clearance);
        r_out = r_in + wall;
        difference() {
            offset(r = r_out)
                flower(0);
            offset(r = r_in)
                flower(0);
        }
    }
}

module nested_spiral_layer(layer, height = straight_thread_height, clearance = nested_spiral_clearance, wall = nested_spiral_wall) {
    linear_extrude(height, twist = height / spiral_height * 360, convexity = 10)
        nested_spiral_profile(layer, clearance, wall);
}

module nested_spiral(layers = nested_spiral_layers, height = straight_thread_height, clearance = nested_spiral_clearance, wall = nested_spiral_wall, spread = false, gap = 5) {
    r0 = blade_length / 2 - clearance;
    step = wall + clearance;
    for (i = [0 : layers - 1]) {
        x = spread ? i * (2 * r0 + gap) + step * i * i : 0;
        translate([x, 0, 0])
            nested_spiral_layer(i, height, clearance, wall);
    }
}

module corn_external_thread(height = corn_thread_height) {
    r1 = blade_length / 2 + thread_wall_size;
    r2 = blade_width/2;
    h = height - r2;
    intersection() {
        union() {
            cylinder(h, r1, r2);
            translate([0, 0, h]) sphere(r2);
        }
        spiral(height, wall_size);
    }
}
module corn_internal_thread(height = corn_thread_height) {
    r1 = blade_length / 2 + thread_wall_size;
    r2 = blade_width/2+wall_size;
    h = height - r2;
    difference() {
        difference() {
            cylinder(h, r1, r2);
            spiral(height, 0);
        }
        translate([r1, r1, h-r2]) cube(r1*1.5);
    }
}

//translate([blade_length*1.2, blade_length*1.2, 0]) external_thread();
//translate([0, blade_length*1.2, 0]) spiral_internal_thread();
//translate([blade_length*2.4, blade_length*1.2, 0]) straight_internal_thread();
//translate([0, -blade_length*1.2, 0]) corn_external_thread();
//translate([blade_length*1.2, -blade_length, 0]) corn_internal_thread();
translate([0, blade_length*3, 0]) nested_spiral();
