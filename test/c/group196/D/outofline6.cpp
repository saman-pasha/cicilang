struct D { static int f(); int g(); }; int D::f() { return 1; } int D::g() const { return 1; }
