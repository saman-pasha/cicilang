struct S { static int s(char *p) { return 1; } static int s2(char *) { return 1; } };
struct P { int x; }; struct Q { Q(int); }; 
struct R { static int a(int *p); int b(P *q); static void c(const P &q, int *r); static void e(Q q); static void f(int, char *z); };
void k() { S::s({2.5}); S s; s.s({2}); R::a({"x"}); R r; r.a({2.5}); r.b({1}); }
void k2() { S::s2({2.5}); R::c({1}, {2}); R::e({"a"}); R::f(1, {3}); S::s(2.5); }
