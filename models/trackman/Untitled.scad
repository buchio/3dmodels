include <BOSL2/std.scad>
include <BOSL2/isosurface.scad>
spec = [
    move([0, 0, 0]), mb_sphere(3),
    // move([4, 0, 0]), mb_disk(1, 2, influence=.5),
    move([5, 0, 0]), mb_disk(1, 2, influence=.2),
    move([6, -.5, 0]), mb_disk(.5,1.5), 
    move([8, -2, 0]), mb_disk(.5,2), 
    move([10, -3, 0]), mb_disk(.5,2), 
    ];
speclen = 8;
vs = .75;
bb = [[-16,-7,0], [16,7,7]];

    

color("blue", .5) {
    for( i = [0: 2: speclen]) {
        metaballs([spec[i], spec[i+1]], voxel_size=vs, bounding_box=bb);

    }
}

color("red", .5)    
metaballs(spec, voxel_size=vs, bounding_box=bb);
    
