// what 1.6.68's rule of C++'s operators over a pointer keeps, each as clang++ builds it: a pointer less one of its type or of
// another qualification, a pointer and an integer, a bool or an enumerator added, the null pointer constants compared, the
// pointers to a class and its base compared, a void pointer compared, an array beside a pointer, an `auto' difference added
// to a pointer, and a template's and a lambda's pointers
#include <cstddef>
#include <cstdio>
struct A { int a; };
struct D : A { int d; };
enum E { one = 1, two = 2 };
template <class T> long dist(T *p, T *q) { return p - q; }
template <class T> auto self(T *p) { return p; }
int main() {
  int a[5] = {10, 20, 30, 40, 50}; int *p = a, *q = a + 3; const int *cp = a + 1; void *vp = a;
  D d; A *pa = &d; D *pd = &d; int **pp = &p; const int *const *cpp = &cp;
  std::printf("%ld %ld %d %d %d\n", (long)(q - p), (long)(cp - p), *(p + 1), *(2 + p), *(q - 1));
  p += 2; std::printf("%d %d %d\n", *p, *(p + true), *(p - two));
  std::printf("%d %d %d %d %d\n", p == nullptr, p != 0, p == NULL, nullptr == q, q != p);
  std::printf("%d %d %d %d\n", p < q, cp >= a, p == cp, cp != q);
  std::printf("%d %d %d %d\n", pa == pd, vp == a, a == p - 2, pp == cpp);
  char buf[8]; char *f = buf, *l = buf + 5; auto dd = l - self(f); char *g = f + dd;
  std::printf("%d %d %ld\n", (int)dd, (int)(g - buf), dist(q, p));
  auto lam = [](int *x, int *y) { return x < y ? (int)(y - x) : -1; };
  std::printf("%d %d\n", lam(a, q), *(&a[4] - one));
  return 0;
}
