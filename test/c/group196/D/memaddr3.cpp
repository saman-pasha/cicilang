extern "C" int printf(const char *, ...);
struct A { int a = 1; int fa() { return a; } }; struct B { int b = 2; int fb() { return b; } }; struct P0 { long q = 9; };
struct C : A, B { int c = 3; int v = 4; virtual int vf() { return c + 10; } };
struct D : P0, B { int d = 5; }; struct E : P0, D { int e = 6; };
struct Using : A, B { using B::b; using A::a; };
int B::*g0 = &C::b;
int C::*g1 = static_cast<int C::*>(&B::b);
int E::*g2 = static_cast<int D::*>(&B::b);
int (E::*g3)() = &D::fb;
int (C::*const tab[])() = {&C::fa, &C::fb, &C::vf};
int C::*g4 = nullptr, C::*g5 = static_cast<int A::*>(nullptr), C::*g6 = &A::a;
struct Row { const char *n; int C::*m; int (C::*h)(); };
static const Row rows[] = {{"a", &C::a, &C::fa}, {"b", &C::b, &C::fb}, {"c", &C::c, &C::vf}, {"none", nullptr, nullptr}};
template <class K, class T> int where(T K::*) { return int(sizeof(K)); }
int main() {
  C x; E e; Using u; static_cast<D &>(e).b = 7;
  printf("%d %d %d %d\n", x.*g0, x.*g1, e.*g2, (e.*g3)());
  for (auto t : tab) printf("%d ", (x.*t)());
  printf("%d %d %d\n", g4 == nullptr, g5 == nullptr, x.*g6);
  for (auto &r : rows) if (r.m) printf("%s=%d,%d ", r.n, x.*r.m, (x.*r.h)());
  static int (E::*sl)() = &E::fb; static int E::*sd = &E::d; int E::*ld = &E::b;
  printf("%d %d %d\n", (e.*sl)(), e.*sd, e.*ld);
  printf("%d %d %d %d\n", where(&Using::b), where(&C::c), where(&C::b), u.*&Using::b);
  return 0;
}
