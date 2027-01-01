// 1.6.214: a class whose first base is empty and a later one has bytes is not empty: what is derived from it lies after it
extern "C" int printf(const char *, ...);
struct Empty {}; struct L0 { [[no_unique_address]] Empty v; }; struct L1 { int w; int g() { return w; } };
struct Im : L0, L1 { int f() { return g(); } };
struct Tu : Im { int z; int h() { return z; } };
struct Ic : L0, L1 { constexpr Ic(int x) : L1{x} {} };
struct Tc : Ic { int z = 9; constexpr Tc(int x) : Ic(x) {} };
struct Td : L0, Tu { char c; };
static_assert(sizeof(Tu) == 8 && sizeof(Im) == 4 && sizeof(Tc) == 8 && sizeof(Td) == 12);
int main() {
  Tu t; t.w = 5; t.z = 1; Tc c(7); Td d; d.z = 3; d.w = 4; d.c = 'c';
  printf("%d %d %d %d %d %d %d %c\n", t.w, t.z, t.f(), t.h(), c.w, c.z, d.w + d.z, d.c);
}
