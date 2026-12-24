#include <cstdio>
#include <vector>
struct It { int *p; It operator+(int n) const { return It{p + n}; } int *operator-(int n) const { return p - n; } long *operator*(int) const { static long l; return &l; } int &operator*() const { return *p; } int *operator[](int n) const { return p + n; } };
struct B { int x; }; struct D : B { int y; };
long *operator+(B &, long l) { static long v; v = l; return &v; }
int *pick(int *a, long) { return a + 1; }
char *pick(char *a, int) { return a + 2; }
struct M { int *f(int) { return &v; } const char *f(char) { return "c"; } int v = 4; template <class T> T *t(T *q) { return q + 1; } };
int main() {
  int a[5] = {1, 2, 3, 4, 5}; const int *cp = a; int *p = a + 1; It it{a + 2}; D d; B b; D *pd = &d; B *pb = pd;
  auto r = it - 1; auto t = it * 2; auto u = it[1]; long l = 0; long *lp = &l;
  auto x = p ? p : nullptr; auto y = p ? cp : p; auto z = pd ? pb : pd; auto n = p - a; auto w = &a[1]; auto v = b + 3L; auto k = (l = 3, a + 2); auto e = &*p; auto i = *a + 1;
  printf("%d %d %d %d\n", r == p, t == lp, u - a == 3, x == p);
  printf("%d %d %d %d %d %d %d\n", y == p, z == pd, (int)n, *(p + n), w == p, v == lp, (int)(k - p));
  printf("%d %d\n", e == p, p + i == a + 3);
  int gi = *pick(a, 1L); M m; auto mc = m.f('c');
  printf("%d %d\n", gi == 2, *mc);
  std::vector<int> vec{1, 2, 3}; auto vd = vec.data(); auto vb = vec.begin() + 1; auto q = &vec[0]; printf("%d %d %d\n", vd == q, *vb, (int)(vec.end() - vb));
  auto j = 3; auto dd = vd + j - vd; printf("%d %d\n", (int)dd, (int)(vd + dd - q));
}
