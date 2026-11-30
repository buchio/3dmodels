include <BOSL2/std.scad>

$fn=32;


difference() {
    union() {
        cuboid(
            [39,39,30], rounding=5,
            edges=[FWD+LEFT, FWD+RIGHT, BACK+LEFT, BACK+RIGHT]
        );
        
        translate([0, 0, 15]) 
        cuboid(
            [39,46,3], rounding=5,
            edges=[FWD+LEFT, FWD+RIGHT, BACK+LEFT, BACK+RIGHT],
            $fn=24
        );

        translate([0, 0, -15]) 
        cuboid(
            [39,46,3], rounding=5,
            edges=[FWD+LEFT, FWD+RIGHT, BACK+LEFT, BACK+RIGHT],
            $fn=24
        );


        rotate([0, 90, 0]) cylinder(46, 3.5, 3.5, center=true);
        
    }

    union() {
        cube([3, 50, 100], true);
        cylinder(100, 18, 18, true);
    }
}