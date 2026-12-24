struct H { void *p; H() = default; H(int) {} };
struct Out { struct In { int r = 5; H h; }; int f() { In x; return x.r; } };
