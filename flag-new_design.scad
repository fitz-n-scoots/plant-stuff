post_height = 120;

skewer_width = 7;

skewer_height = post_height - 10;

post_rad = 15;

flag_width = 120;

flag_height = post_height;

base_thickness = post_rad;

difference(){
  union(){
    cylinder(h = post_height , r = post_rad);
    translate([0,-base_thickness/2,0])
      cube([flag_width,base_thickness,flag_height]);
  }
  cylinder(r = skewer_width , h = skewer_height);
}


