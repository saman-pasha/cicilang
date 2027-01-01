extern "C" int printf(const char *, ...);
namespace n { int t = 3; enum { en = 5 }; namespace m { int u = 9; } } namespace z = n; int main() { int t = 6, u = 7, en = 8; printf("%d %d %d\n", z::t, t, z::en); { namespace y = n; namespace w = y::m; y::t++; printf("%d %d %d %d\n", y::t, w::u, z::m::u, u); auto l = [&] { return y::t * 10 + t; }; printf("%d\n", l()); } for (int t = 0; t < 1; t++) printf("%d\n", z::t + t); }
namespace q { namespace al = n; int f(int t) { return al::t - t; } } static int zz = printf("%d %d\n", q::f(1), q::al::t);
