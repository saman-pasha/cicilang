struct V3 { int k; operator int(this V3 &s) { return 1; } };
int go3() { const V3 v{}; int i = v; return 0; }
struct V4 { int k; operator int() { return 1; } };
int go4() { const V4 v{}; int i = v; return 0; }
