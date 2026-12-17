// Run: openscad -o /tmp/discard.stl dry-box-rack-test.scad
include <dry-box-rack.scad>
eps = 0.001;
module eq(l,a,e) { echo(l,actual=a,expected=e); assert(abs(a-e)<eps,l); }
module ok(l,v,c) { echo(l,v); assert(c,l); }
eq("A: gap between rails clears the body", pitch-rail_w, Body_width+2*Body_clearance);
eq("B: gap between ridges clears the lid", pitch-ridge_w, Lid_width+2*Lid_clearance);
ok("C: lid stays on the rail in the worst position", engagement, engagement>=min_engagement);
ok("D: both pegs on cell centres, a whole number of cells apart", [peg_z,peg_lo],
   abs((peg_z/grid)%1)==.5 && abs((peg_lo/grid)%1)==.5 && ((peg_z-peg_lo)/grid)%1==0);
ok("E: strut centred on the bottom peg, its gussets on the bottom block",
   [strut_root + (strut_t+2)/2 - peg_lo, strut_root-strut_gusset-plate_bot, lo_block_top-(strut_root+strut_t+2+strut_gusset)],
   abs(strut_root + (strut_t+2)/2 - peg_lo) < eps && strut_root-strut_gusset-plate_bot >= plate_r+front_ch
   && strut_root+strut_t+2+strut_gusset <= lo_block_top);
ok("F: slot clears the peg head (radial, depth)",
   [mc_inner-peg_head_r, mc_mouth-peg_neck_r, mc_depth-peg_proud],
   mc_inner>peg_head_r && mc_mouth>peg_neck_r && mc_depth>peg_proud);
tip = tilt_pt([rail_l, 0]);
ok("G: rail tip reaches past the box's centre of mass, and is shorter than the lid",
   [tip[0], box_cg, Lid_depth], tip[0] - box_cg >= 15 && tip[0] < box_x0 + Lid_depth);
ok("H: entry hole passes the peg head; rest is half a cell above it",
   [mc_open_floor-peg_head_r, peg_z-open_z, peg_lo-open_lo],
   mc_open_floor>peg_head_r && peg_z-open_z==grid/2 && peg_lo-open_lo==grid/2);
ok("I: tilt makes the box slide back, gently (degrees)", Rail_tilt, Rail_tilt>=2 && Rail_tilt<=6);
strut_slope = atan((strut_pts[4][1]-strut_root)/(strut_pts[4][0]-plate_t));
ok("J: strut overhang as printed (deg from vertical)", strut_slope, strut_slope<=50);
ok("K: end bracket keeps the whole strut; its wall closes the cut ridge inside the ridge",
   [end_rail, end_wall_y, ridge_w/2], end_rail>=strut_w/2
   && (end_wall_y == end_rail || end_wall_y == ridge_w/2) && end_wall_y <= ridge_w/2);
ok("L: walls round the slots and entry holes",
   [(mc_back_w-2*mc_inner)/2, plate_t-mc_depth, plate_top-(peg_z+mc_inner),
    open_z-mc_open_back-mc_block_bot, lo_block_top-(peg_lo+mc_inner), open_lo-mc_open_back-plate_bot],
   (mc_back_w-2*mc_inner)/2>=3.8 && plate_t-mc_depth>=2.2 && plate_top-(peg_z+mc_inner)>=3.8
   && open_z-mc_open_back-mc_block_bot>=3 && lo_block_top-(peg_lo+mc_inner)>=3.8
   && open_lo-mc_open_back-plate_bot>=3);
ok("M: standard Multiconnect back: 6.4 thick, one cell wide", [plate_t, mc_back_w],
   plate_t==6.4 && mc_back_w==grid);
ok("N: detent grips the peg head, rest pocket clears it",
   [peg_head_r-det_neck, det_c, sqrt(pow(peg_head_r,2)-pow(det_neck_z,2))-det_neck],
   det_neck<peg_head_r && det_c>0
   && sqrt(pow(peg_head_r,2)-pow(det_neck_z,2))<det_neck);   // head at rest misses the bump
ok("O: pegs fit the Full board (connector 4.0 proud of a 6.8 board)", board_t, board_t==6.8);
ok("P: rail root cut in front of the top slot's floor", [plate_t-rail_bury, mc_depth],
   plate_t-rail_bury >= mc_depth+1);
// Finish must not cost strength or fit
ok("Q: lid seat stays sharp (chamfers only below; the tip round stays inside the flange and ridge walls)",
   [flange_ch, tip_r], flange_ch<flange_t && tip_r<flange_t-flange_ch && tip_r<ridge_wall && ridge_r<ridge_wall);
ok("R: knee and strut stay inside the rail (clear of the box bodies), below the lid",
   [web_t/2, strut_w/2, rail_w/2], web_t/2 < rail_w/2 && strut_w/2 <= rail_w/2);
function i_round(w, t, r) = let(a=(1-PI/4)*r*r, d=t/2-0.2234*r) w*pow(t,3)/12 - 4*a*d*d;
ok("S: rounded strut at least as stiff as the square 9 mm one (weak axis I, mm^4)",
   [i_round(strut_w, strut_t, strut_r), strut_w*pow(9,3)/12],
   i_round(strut_w, strut_t, strut_r) >= strut_w*pow(9,3)/12);
ok("T: plate corners keep the walls round the slot and entry hole",
   [norm([mc_back_w/2-plate_r, plate_top-plate_r-peg_z])-plate_r-mc_inner,
    norm([mc_back_w/2-plate_r, open_lo-plate_bot-plate_r])-plate_r-mc_open_back],
   norm([mc_back_w/2-plate_r, plate_top-plate_r-peg_z])-plate_r-mc_inner >= 3.85
   && norm([mc_back_w/2-plate_r, open_lo-plate_bot-plate_r])-plate_r-mc_open_back >= 3);
ok("U: plate chamfers stay off the slots", [front_ch+back_ch, (mc_back_w-2*mc_open_back)/2],
   back_ch < (mc_back_w-2*mc_open_back)/2 && front_ch < plate_t-mc_depth);
// Layout on a contiguous openGrid board
ok("V: bracket spacing is whole cells, and the fewest that fit the lid",
   [cells, pitch, cells_auto],
   pitch == cells*grid && cells == round(cells) && cells == max(Cells_per_box, cells_auto)
   && (cells_auto-1)*grid - Lid_width - 2*Lid_clearance < min_ridge);
ok("W: row spacing is whole cells, and the fewest that let a box lift out",
   [row_cells, row_pitch, row_auto],
   row_pitch == row_cells*grid && row_pitch >= box_h_tilted
   && row_cells == max(Cells_per_row, row_auto)
   && (row_auto-1)*grid < box_h_tilted + Row_margin);
ok("X: each bracket stays inside its own cell column", [mc_back_w, plate_w, rail_w],
   mc_back_w <= grid && plate_w <= grid);
ok("Y: rows never collide: plates apart, no shared peg cell",
   [row_pitch - (plate_top - plate_bot), (row_pitch - (peg_z - peg_lo))/grid],
   row_pitch >= plate_top - plate_bot && row_pitch != peg_z - peg_lo);
eq("Z: board width for the row (cells)", board_cols, Boxes_per_row*cells + 1);
// Printable standing on the plate, no supports
ok("AA: tilted rail reaches back to its cut plane everywhere (root buried, no gap)",
   [plate_t-rail_back*cos(Rail_tilt)+rail_h*sin(Rail_tilt), plate_t-rail_bury],
   plate_t-rail_back*cos(Rail_tilt)+rail_h*sin(Rail_tilt) < plate_t-rail_bury);
// Strength at Box_mass (one box per Middle bracket); see the contract's Load section
ok("AC: strut, as a 2-loop skin with the infill ignored, buckles at 6x its load or more (N)", [strut_c, strut_euler], strut_euler >= 6*strut_c);
gw = ridge_w/2; f = rail_w/2;
rr = [[-f,f,-flange_t,0],[-web_t/2,web_t/2,-rail_h,-flange_t],[-gw,-gw+ridge_wall,0,ridge_h],
      [gw-ridge_wall,gw,0,ridge_h],[-gw+ridge_wall,gw-ridge_wall,ridge_h-ridge_wall,ridge_h]];
ra = [for (r = rr) (r[1]-r[0])*(r[3]-r[2])];
rA = ra[0]+ra[1]+ra[2]+ra[3]+ra[4];
rz = (ra[0]*(rr[0][2]+rr[0][3]) + ra[1]*(rr[1][2]+rr[1][3]) + ra[2]*(rr[2][2]+rr[2][3])
      + ra[3]*(rr[3][2]+rr[3][3]) + ra[4]*(rr[4][2]+rr[4][3]))/2/rA;
ri = [for (i = [0:4]) let(r = rr[i], h = r[3]-r[2]) (r[1]-r[0])*pow(h,3)/12 + ra[i]*pow((r[2]+r[3])/2 - rz, 2)];
rI = ri[0]+ri[1]+ri[2]+ri[3]+ri[4];
rail_sag = load_n*(strut_pts[4][0]-plate_t)/4*(rz+rail_h)/rI + rail_tension/rA;  // box as one point load mid-span
ok("AD: rail bending across layers stays under 3 MPa (PETG layers ~20 MPa)", [rail_sag], rail_sag < 3);
ok("AB: flange and knee start on solid plate (inside the plate's front chamfer)",
   [top_w - front_ch, rail_w/2, plate_bot, -rail_h-knee],
   top_w - front_ch >= rail_w/2 && plate_bot < -rail_h-knee);
ok("AE: web-bottom round starts at the strut's end and clears the web fillet",
   [end_ch, rail_h - flange_t - web_fillet], end_ch == strut_end && end_ch <= rail_h - flange_t - web_fillet);
ok("AF: wall plate spans whole grid cells, edges on cell lines",
   [plate_top/grid, plate_bot/grid], abs(plate_top/grid - round(plate_top/grid)) < eps && abs(plate_bot/grid - round(plate_bot/grid)) < eps);
