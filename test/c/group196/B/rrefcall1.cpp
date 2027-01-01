// ... and an object's call, a closure's and a temporary's that only an rvalue reference would take (1.6.214)
struct S { static void st(int &&x) {} S(int &&x) {} S() {} void operator()(int &&x) {} };
struct T { void m(S &&s) {} };
struct U { void operator()(char &&x, long) {} };
int a() { int i = 1; S s; s(i); return 0; }
int b() { int i = 1; auto l = [](int &&x) { return x; }; l(i); return 0; }
int c() { char q = 1; U u; u(3, 1); u(q, 2); return 0; }
int d() { int i = 1; S s; s.st(i); T t; t.m(s); return 0; }
