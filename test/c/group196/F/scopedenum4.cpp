extern "C" int printf(const char *, ...);
enum class E { a, b, c }; enum U { u, v, w };
E &operator++(E &e) { e = E(int(e) + 1); return e; } E operator++(E &e, int) { E t = e; ++e; return t; }
U operator++(U &e, int) { U t = e; e = U(e + 2); return t; } E operator+(E a, int k) { return E(int(a) + k); } bool operator!(E e) { return e == E::a; } constexpr E operator|(E a, E b) { return E(int(a) | int(b)); } E &operator|=(E &a, E b) { return a = a | b; }
int operator-(E e) { return -int(e); } int operator*(E, E) { return 77; }
int main() { E e = E::a; E f = e++; ++e; U x = u; U y = x++; E g = E::a + 1; printf("%d %d %d %d %d %d %d\n", int(e), int(f), x, y, int(g), !e, !f); g |= E::c; printf("%d %d %d %d\n", int(g | E::b), -e, e * f, e == E::c && f < g); switch (g) { case E::a: return 1; case E::a | E(3): printf("three\n"); default:; } int ar[3] = {4, 5, 6}; printf("%d %d\n", ar[int(E::b)], u ? 1 : ar[w]); }
