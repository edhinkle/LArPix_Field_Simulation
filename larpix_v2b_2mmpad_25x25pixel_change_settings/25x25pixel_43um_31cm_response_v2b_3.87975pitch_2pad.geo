SetFactory("OpenCASCADE");
Merge "25x25pixel_3_87975pitch_2pad_only.step";
Merge "96_994mm_FR4.step";

n_pixels = 625;
FR4_vol  = 626;
Readout  = 1;

// Drift volume (just a box for now)
box_h = 310;
box_l = 96.99375;
box_w = 96.99375;
vol_bound = newv;
Box(vol_bound) = {-box_l/2, -box_w/2, 0, box_l, box_w, box_h};

// Fragment EVERYTHING against everything: pixels, FR4, drift box
BooleanFragments{ Volume{1:n_pixels}; Volume{FR4_vol}; Delete; }{ Volume{vol_bound}; Delete; }

// Find the drift volume: the one whose top reaches z = box_h
eps = 1e-3;
vols() = Volume{:};
n_drift = 0;
For k In {0:#vols[]-1}
    bb() = BoundingBox Volume{vols[k]};
    If (bb[5] > box_h - eps)
        vol_drift = vols[k];
        n_drift += 1;
    EndIf
EndFor
// Check drift volume numbering 
Printf("Total volumes: %g, drift candidates: %g, vol_drift = %g", #vols[], n_drift, vol_drift);

// ---- Physical groups (only now, after the geometry is final) ----
// Create the counters.
n_physv = 1; // physical volumes
n_physs = 1; // physical surfaces

// First pixel is readout pixel
Physical Volume("Readout_Pixel", n_physv) = {Readout}; n_physv += 1;
s() = Abs(Boundary{Volume{Readout};});
Physical Surface(n_physs) = {s()}; n_physs += 1;

// Create physical volumes for other pixels 
For i In {1:n_pixels}
	If (i != Readout)
    	Physical Volume(n_physv) = {i}; n_physv += 1;
    	s() = Abs(Boundary{Volume{i};});
    	Physical Surface(n_physs) = {s()}; n_physs += 1;
	EndIf
EndFor

Physical Volume("Drift", n_physv) = {vol_drift}; n_physv += 1;
Physical Volume("FR4", n_physv) = {FR4_vol}; n_physv += 1;

// Check FR4 volume
bb_fr4() = BoundingBox Volume{FR4_vol};
Printf("FR4 bbox: %g %g %g  %g %g %g", bb_fr4[0], bb_fr4[1], bb_fr4[2], bb_fr4[3], bb_fr4[4], bb_fr4[5]);

// Top plate: select by position rather than by index
top() = Surface In BoundingBox{-box_l/2-eps, -box_w/2-eps, box_h-eps,
                                box_l/2+eps,  box_w/2+eps, box_h+eps};
Physical Surface(n_physs) = {top()}; n_physs += 1;
// Check top plate surface
Printf("Top plate surfaces: %g (tag %g)", #top[], top[0]);


// ---- Mesh settings (unchanged) ----
Mesh.MeshSizeExtendFromBoundary = 0;
Mesh.MeshSizeFromPoints = 0;
Mesh.MeshSizeFromCurvature = 0;


//+
Field[1] = Box;
//+
Field[1].VIn = 1.0;
//+
Field[1].VOut = 5;
//+
Field[1].XMax = 60;
//+
Field[1].XMin = -60;
//+
Field[1].YMax = 60;
//+
Field[1].YMin = -60;
//+
Field[1].ZMax = 40;
//+
Background Field = 1;

Mesh.ScalingFactor=0.1;
