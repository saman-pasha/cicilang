// C's indirection through a pointer to void, and the void place that is assigned
struct S { int a; };
int f1(void *v) { return *v; }
int f2(void *v) { return (*v).a; }
int f3(void *v) { *v; (void)*v; &*v; return 0; }
int f4(void *v) { *v = 1; return sizeof(*v); }
int f5(void *v, int c) { return c + *v; }
int f6(void *v, int c) { return v[1]; }
void f7(void *v, int c) { return *v; }
int f8(const void *v, int c) { if (*v) return 1; return !*v; }
void g1(void *v, const void *w, int c) { *v = 1; *w = 1; v[1] = 2; *v += 1; ++*v; (c ? *v : *w); *v = *v; }
void g2(void *v, int *p) { int x = *v; x = *v; p = &*v; *p = *v;  int y[2] = {*v, 1}; }
