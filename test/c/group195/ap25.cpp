extern "C" int printf(const char *, ...);
namespace n { int x = 3; int & r = x; namespace m { int u = 4; } }
thread_local int tv = 3;
int o = 1;
int & gr = o;
const int c = 4;
const int cx = n::x;
int cy = n::x + 1, cz = ::o, cw = n::m::u + n::r;
struct S { int a; } s = { 5 };
int main() { char tv = 1, gr_1 = 2, c = 3, s = 4, o = 5; decltype(::tv) a = 7; decltype(::gr) b = ::o; b = 9; decltype(::s) t = { 6 }; decltype((::o)) d = ::o; d++; auto f = ::s; const int & q = ::c; const int * p = & ::c; printf("%d %d %d %d %d %d\n", a, ::o, t.a, f.a, q, * p); printf("%d %d %d %d\n", cx, cy, cz, cw); }
