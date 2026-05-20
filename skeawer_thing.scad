include <text_area_lib.scad>



atachment_height = 50;


skeawer_width = 3.5/2;

atachment_radias = skeawer_width + 3;

text_width = 50;
text_hight = 40;
text_thickness = 5;

difference(){
  union(){
    cylinder(r=atachment_radias,h=atachment_height);
      
    translate([0,0,text_hight/2 + atachment_height]) {
      rotate([90, 0, 0]) {
        TA_sized_text_block(["Poblano","Pepper"],text_width,text_hight,text_thickness,true);
        cube([text_width,text_hight,text_thickness/2],center=true);
        }
      }
    }
    
    
    
  cylinder(r=skeawer_width , h=atachment_height-3);
}

