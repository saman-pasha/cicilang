struct H { void *p = nullptr; H() = default; H(int) {} };
struct In { int r = 5; H h; };
int f() { In x; return x.r; }
