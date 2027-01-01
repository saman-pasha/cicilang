// ptropskept2.cpp (1.6.69): what the rule of C++'s operators over a pointer keeps where an operand is a call, a
// conditional or another operator: a call's integer, pointer and null pointer added or compared, a member's, a
// template's, a lambda's and a pointer's call, a C function's result, a conditional of one type or with nullptr, an
// operator's integer and pointer, and the steps and compound assignments of a pointer to an object
#include <cstdio>
#include <cstring>
#include <cstdlib>
static int a[8] = {1, 2, 3, 4, 5, 6, 7, 8};
static int two() { return 2; }
static long three() { return 3; }
static int *at(int i) { return a + i; }
static const int *cat(int i) { return a + i; }
static void *vat(int i) { return a + i; }
struct S { int *p; int *get() const { return p; } int n() const { return 1; } };
template <class T> T *id(T *x) { return x; }
template <class T> T add(T x) { return x + 1; }
enum E { e1 = 1, e2 };
static E pick() { return e2; }
int main(int argc, char **) {
  int *p = a, *q = a + 3; bool c = argc > 0; S s{a + 5};
  auto l = [](int k) { return a + k; };
  int *(*fp)(int) = at;
  long r1 = p + two() - a, r2 = at(4) - p, r3 = q - at(1), r4 = p + three() - a;
  int c1 = p == at(0), c2 = q != cat(3), c3 = p < at(2), c4 = p == vat(0), c5 = at(1) == nullptr;
  long r5 = s.get() - p, r6 = p + s.n() - a, r7 = id(q) - p, r8 = p + add(3) - a, r9 = l(6) - p, r10 = fp(7) - q;
  long r11 = p + std::strlen("abcd") - a, r12 = p + pick() - a;
  long r13 = (c ? q : p) - p, r14 = p + (c ? 1 : 2) - a, r15 = (c ? q : nullptr) - p;
  int c6 = p == (c ? p : nullptr), c7 = q > (c ? p : q);
  long r16 = p + (two() * 3) - a, r17 = (p + 1) - p, r18 = q - (p + 1), r19 = p + -(-two()) - a;
  int c8 = (p + 1) == at(1), c9 = (q - 1) < q;
  int *m = p; m++; ++m; m += two(); m -= three(); m--; --m; m += pick();
  long r20 = m - p;
  std::printf("%ld %ld %ld %ld %d %d %d %d %d\n", r1, r2, r3, r4, c1, c2, c3, c4, c5);
  std::printf("%ld %ld %ld %ld %ld %ld %ld %ld\n", r5, r6, r7, r8, r9, r10, r11, r12);
  std::printf("%ld %ld %ld %d %d %ld %ld %ld %ld %d %d %ld\n", r13, r14, r15, c6, c7, r16, r17, r18, r19, c8, c9, r20);
  void *vp = std::malloc(4); int ok = vp == vat(0) || vp != nullptr; std::free(vp);
  return ok - 1;
}
