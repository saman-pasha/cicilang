template <class T> int h(T); int g(int); int g(long);
void a() { double (*p)(char *) = h; }
void b() { int (*p)(int, int) = &h; }
void c() { auto q = h; }
void d() { auto q = g; }
void e() { h; }
void f() { &g; }
struct S { static int s(int); static int s(long); int m(int); int m(long); };
void i() { double (*p)(int) = S::s; }
void j() { int (*p)(char) = &S::s; }
void k() { int (S::*p)(char) = &S::m; }
void l() { auto p = &S::m; }
void m() { auto p = S::s; }
void n() { S::s; }
int main() { return 0; }
