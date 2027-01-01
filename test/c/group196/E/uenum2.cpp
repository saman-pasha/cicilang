// beside enumerators, objects and parameters of the names
#include <cstdio>
enum { t = 11 }; enum class E { t = 5, u }; int v = 1; enum class G { v = 3 }; enum P { pa = 1, pb = 2 };
int f() { using E::t; return (int) t; } int g() { using enum G; return (int) v; } int h(int v) { { using G::v; return (int) v; } }
int main() { int pa = 50; { using enum P; printf("%d %d\n", pa, pb); } printf("%d %d %d %d %d %d\n", f(), g(), h(9), pa, t, v); auto l = [](E e) { using enum E; switch (e) { case t: return 1; case u: return 2; } return 3; }; printf("%d %d\n", l(E::u), l(E::t)); { using enum E; E ev = u; int a[(int) u]; printf("%d %d\n", (int) (sizeof a / 4), ev == t); } }
