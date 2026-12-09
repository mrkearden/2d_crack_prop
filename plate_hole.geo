//-----------------------------------------------------------------------------
// plate_hole.geo
// 2D Plate with Central Hole (Abaqus Benchmark 1.19.2 Geometry)
// Dimensions: W = 0.34 m, H = 0.20 m, Hole Radius R = 0.02 m
//-----------------------------------------------------------------------------
SetFactory("OpenCASCADE");

W = 0.34;
H = 0.20;
R = 0.02;

// Mesh sizes (l0 = 0.002 m -> h_fine <= 0.001 m)
h_coarse = 0.012;
h_fine   = 0.0008;

// 1. Create outer rectangle centered at (0,0) and subtract central hole
Rectangle(1) = {-W/2, -H/2, 0, W, H};
Disk(2)      = {0, 0, 0, R, R};
BooleanDifference(3) = { Surface{1}; Delete; }{ Surface{2}; Delete; };

// 2. Refine mesh around the hole and along the horizontal fracture ligament
Field[1] = Box;
Field[1].VIn  = h_fine;
Field[1].VOut = h_coarse;
Field[1].XMin = -W/2;
Field[1].XMax =  W/2;
Field[1].YMin = -0.025;
Field[1].YMax =  0.025;
Field[1].Thickness = 0.03; // Smooth transition from 0.8 mm to 12 mm

Background Field = 1;

// Prevent Gmsh from overriding the Box field with boundary point sizes
Mesh.MeshSizeExtendFromBoundary = 0;
Mesh.MeshSizeFromPoints = 0;
Mesh.MeshSizeFromCurvature = 0;

// 3. Assign Physical Groups matching case.sif Boundary Condition IDs
// Curve tags for BooleanDifference rectangle + circle in OpenCASCADE:
//   Left: 6, Top: 5, Right: 7, Bottom: 8, Hole Circle: 9
// Use BoundingBox selection so tag numbering is 100% deterministic:
eps = 1e-5;
BottomCurve[] = Curve In BoundingBox{-W/2-eps, -H/2-eps, -eps, W/2+eps, -H/2+eps, eps};
TopCurve[]    = Curve In BoundingBox{-W/2-eps,  H/2-eps, -eps, W/2+eps,  H/2+eps, eps};
HoleCurve[]   = Curve In BoundingBox{-R-eps,   -R-eps,   -eps, R+eps,    R+eps,   eps};

Physical Surface("Plate", 1)         = {3};
Physical Curve("Bottom Edge", 1)     = {BottomCurve[]};
Physical Curve("Top Pulled Edge", 2) = {TopCurve[]};
Physical Curve("Hole Boundary", 3)   = {HoleCurve[]};

Mesh 2;