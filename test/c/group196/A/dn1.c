/* a name declared twice in a block (1.6.201; C17 6.7/3, 6.7.2.3/1) */
void a(int P) { enum { d = 1 }; enum { d = 2 }; }
void b(int P) { int g; enum { g = 1 }; }
void c(int P) {
  enum { g = 1,
         h };
  int g;
  typedef int h;
}
void d(int P) { typedef int t; int t; }
void e(int P) { typedef int t; typedef long t; }
void f(int P) { struct s { int a; } x; struct s { int b; } y; }
void g(int P) { enum e { A }; enum e { B }; enum f { A }; }
void h(int P) { enum { P }; }
void i(int P) { typedef int P; }
void j(int P) { int hh(void); int hh; }
void k(int P) { struct s { enum { A } m; enum { A } n; }; }
void l(int P) { switch (P) { case 1: ; enum { A }; default: ; enum { A }; } }
void m(int P) { { { union u { int a; }; union u { int a; }; } } }
int n(int P) { return ({ enum { Z }; enum { Z }; P; }); }
