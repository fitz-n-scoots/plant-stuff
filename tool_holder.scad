difference(){
cube ([100,150,100], center = true);

translate([0,10,0])
cube ([90,150,90], center = true);
}
translate([35,70,60])
rotate([90,0,0])
cylinder(r=15 , h=8);

translate([-35,70,60])
rotate([90,0,0])
cylinder(r=15 , h=8);

translate([35,-60,60])
rotate([90,0,0])
cylinder(r=15 , h=8);

translate([-35,-60,60])
rotate([90,0,0])
cylinder(r=15 , h=8);