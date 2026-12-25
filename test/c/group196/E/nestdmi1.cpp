extern "C" int printf(const char *, ...);
struct Any { template<class T> struct Bx { T v; }; Bx<int> bx{3}; Bx<int> by = {4}; Bx<int> bz = Bx<int>{5}; int f() { Bx<int> q{6}; return q.v; } };
int main() { Any a1; printf("%d %d %d %d\n", a1.bx.v, a1.by.v, a1.bz.v, a1.f()); }
