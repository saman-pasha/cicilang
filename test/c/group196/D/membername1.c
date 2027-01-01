typedef struct pt { int x; } pt_t; typedef struct { int y; } an_t; typedef pt_t *pp; union un { int u; }; typedef pt_t arr_t[2]; int f(pt_t *p) { return p->q; }
