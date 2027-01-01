struct P3 { int x; const char *z; }; P3 mk() { return P3{ 1, "z" }; }
int f() { P3 r = mk(); return r.z[0]; }
int g() { auto [x, z] = mk(); return x + z[0]; }
