// arrays of functions by a typedef, and what uses them (1.6.214)
typedef int F(int); typedef F G; int g(int); int h(int); typedef F *P;
F t[2];
static F tab[] = { g, h };
extern G e[]; extern F *p4;
F *v[2] = { g, h }; P w[2] = { g, h };
int f(int x) { F z[3]; F *p = g; P q[2] = { p, p }; return (*v[0])(x) + v[1](x) + p(1) + q[0](1); }
typedef F A[2];
int (*r[2])(int); int s[2](int); F m[2][3];
int f3(int x) { F z[3]; z[0](1); z[1] = g; return t[0](1) + tab[1](2) + tab[0](x); }
int k3(int x) { return (*t[0])(1) + sizeof(tab) + x; }
int f4(int x) { return g[1] + p4[2](1) + (*v)[1](2) + x[p4] + 2[g]; }
