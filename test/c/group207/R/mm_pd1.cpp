#include <cstdio>
#include <cstddef>
#include <functional>
struct A { int v; }; static int acc(int k, A *a, unsigned *u) { return k + (a == nullptr) + (u == NULL) * 2; }
struct S { static constexpr auto accept = &::acc; static constexpr int (*two)(int, A *, unsigned *) = acc; int (*m)(int, A *, unsigned *) = acc; int mf(A *a, int k) const { return a ? a->v : k; } };
typedef int (*cb)(void *, const char *, long); static int one(void *p, const char *s, long n) { return (p == 0) + (s == 0) * 2 + (int)n; } static cb pick(int k) { return k ? one : nullptr; }
int main() { S s; const S *p = &s; int (*q)(int, A *, unsigned *) = &acc; auto r = &acc; cb t[2] = {one, one}; int (S::*mp)(A *, int) const = &S::mf; std::function<int(A *, int)> fn = [](A *a, int k) { return a == NULL ? k : 0; }; int (&rf)(int, A *, unsigned *) = acc;
  printf("%d %d %d %d %d %d\n", S::accept(1, NULL, NULL), S::two(2, 0L, 0), s.m(3, NULL, nullptr), p->m(4, 0, NULL), q(5, NULL, NULL), r(6, NULL, 0));
  printf("%d %d %d %d %d %d %d %d\n", (*q)(7, NULL, NULL), (&acc)(8, NULL, NULL), t[1](NULL, NULL, NULL), pick(1)(NULL, 0, 5), (s.*mp)(NULL, 6), (p->*mp)(0, 7), fn(NULL, 9), rf(1, NULL, NULL)); }
