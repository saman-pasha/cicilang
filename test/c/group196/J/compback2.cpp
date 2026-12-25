// ... and what it takes (1.6.218): an enumeration with an operator of its own, a truth value and a pointer, a pointer's step, the arithmetic conversions, a class's conversion
extern "C" int printf(const char *, ...);
enum E { A, B, C }; E &operator+=(E &a, int b) { a = E(int(a) + b); return a; } E operator|(E a, E b) { return E(int(a) | int(b)); } E &operator|=(E &a, E b) { a = a | b; return a; }
struct S { operator int() const { return 2; } }; struct V { int v; V &operator+=(const char *s) { v += s[0]; return *this; } V &operator+=(decltype(nullptr)) { v = 0; return *this; } };
template <class T> T add(T t) { t += 1; return t; }
int main() {
  E e = A; e += 1; e |= C; int k = 1; long l = 1; char c = 'a'; float f = 1; bool b = false; int a[3] = {1, 2, 3}, *p = a; S s; V v{1};
  k += B; l |= C; k <<= B; k += 1.5; l += k; c += 1; f += k; f *= 2.5; b += p != 0; b |= true; p += 1; p += B; k += s; k += *p; k += p[0] - *a; v += "a"; V w = v; w += nullptr;
  printf("%d %d %ld %c %g %d %d %d %d %d %g\n", e, k, l, c, f, b, *p, v.v, w.v, add(3), add(1.5)); return 0; }
