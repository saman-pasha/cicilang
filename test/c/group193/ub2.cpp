extern "C" int printf(const char *, ...);
namespace a { static union { unsigned x : 4; unsigned y : 3; int i; }; } namespace b { static union { unsigned x : 6; long l; }; struct K { int x = 5; int f() { return x + ::a::x; } static int x2(int x) { return x; } }; } int x = 1000;
int rd() { return a::x * 100 + b::x; } template <class T> T tq(T t) { return t + b::x; }
int main() { a::x = 3; b::x = 33; a::x++; ++a::x; b::x -= 3; b::K k; int y = a::y; printf("%d %d %d %d %d %d %d %d\n", rd(), k.f(), b::K::x2(4), x, y, tq(1), a::i, (int)b::l); { using b::x; printf("%d ", (int)x); } { using namespace a; printf("%d ", (int)y); } for (int x = 0; x < 1; x++) printf("%d\n", x + (int)b::x); auto l = [] { return (int)a::x; }; printf("%d %d\n", l(), (int)sizeof(a::i)); }
