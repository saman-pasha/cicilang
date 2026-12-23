// a name declared twice in a block, C++ (1.6.204; [basic.scope.scope]/4)
void a(int P) { enum { d = 1 }; enum { d = 2 }; }
void b(int P) { int g; enum { g = 1, k }; }
void c(int P) { enum { g = 1 }; int g; }
void d(int P) { typedef int t; using t = long; }
void e(int P) { struct s { int a; }; class s { int b; }; }
void f(int P) { union s { int a; };
  struct s { int b; };
  enum s { Q }; }
void g(int P) { for (int i = 0; i < 2; i++) { enum { i }; } }
void h(int P) { int a, a; }
void i(int P) { auto l = [](int q) { typedef int q; return 1; }; }
template <class T> T j(T P) { enum { P }; return T(); }
void k(int P) { switch (P) { case 1: enum { A }; enum { A }; default:
  enum { A }; } lb: enum { B }; enum { B }; goto lb; }
