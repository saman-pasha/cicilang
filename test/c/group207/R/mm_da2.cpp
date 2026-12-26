const int d[2] = {4, 5};
struct R { int a, b; }; const R r = {2, 3};
void g(int v) { int loc[r.a]; int l2[d[1]]; int l3[v]; (void)loc; (void)l2; (void)l3; }
