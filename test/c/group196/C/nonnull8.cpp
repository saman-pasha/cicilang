int f(int *_Nonnull p, int *q);
int *_Nonnull g(int *_Nonnull p) { if (p) return p; return 0; }
typedef int *_Nonnull NP;
int h(NP p) { return p == 0; }
struct S { int *_Nonnull m; };
int k(struct S *s, int *_Nullable z) { s->m = 0; int *_Nonnull l = 0; h(0); f(z, z); f(0, 0); int *_Nonnull w = z; return *l + *w + (g(z) == 0); }
