// arrays of functions by a typedef (1.6.214)
typedef int F(int); typedef F G; int g(int); int h(int); typedef F *P;
F t[2];
F tab[2];

F *v[2] = { g, h }; P w[2] = { g, h };
int f(int x) { F z[3]; F *p = g; P q[2] = { p, p }; return (*v[0])(x) + v[1](x) + p(1) + q[0](1); }
typedef F A[2];
int (*r[2])(int); int s[2](int); F m[2][3];
