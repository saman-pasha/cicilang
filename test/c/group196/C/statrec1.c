struct P3 { int x; const char *z; }; struct P3 mk(void) { return (struct P3){ 1, "z" }; }
int f(void) { struct P3 r = mk(); return r.z[0]; }
