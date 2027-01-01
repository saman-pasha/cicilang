struct D { static int f(); }; int D::f() { return 1; } int D::f() { return 2; }
