struct S { typedef long *pointer; enum E { A }; struct In { int a; }; void two(pointer); void two(pointer, int); void one(pointer); void e(E); void e(E, int); void i(In); void i(In, int); static void st(pointer); static void st(pointer, int); int operator()(pointer); };
void t(S s, int *p, long *l, S::In in) { s.two(p); s.one(p); s.e(1); s.i(1); s.i(p); S::st(p); s(p); }
void u(S s, int *p, long *l, S::In in) { s.two(l); s.two(nullptr); s.two(0, 1); s.one(l); s.e(S::A); s.e(S::A, 1); s.i(in); s.i({1}); s.i(in, 2); S::st(l); S::st(l, 1); s(l); s(0); }
