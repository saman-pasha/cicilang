// braceelide.cpp (1.6.69): brace elision into a member of a plain struct, as clang++ takes it -- a local, a global, a temporary,
// a struct nested twice, an array of structs and an aggregate class with a member function: each was `cannot initialize a member subobject of type 'int' with an rvalue of
// type 'int *'', the temporary `no owner behind', and C's list `no owner behind: 'o.a''
#include <cstdio>
struct R { int k; int *p; };
struct O { R a; int z; };
struct P { O o; long w; };
struct Q { R r[2]; int n; };
struct OC { R a; int z; int sum() const { return a.k + *a.p + z; } };
int gi = 9;
O go = { 3, &gi, 4 };
int main() {
  int i = 4; O o = { 1, &i, 2 };
  P p = { 5, &i, 6, 7 };
  O t = O{ 8, &gi, 10 };
  Q q = { 13, &i, 14, &gi, 15 };
  OC oc = { 20, &i, 21 };
  std::printf("%d %d %d | %d %d %d | %d %d %d %ld\n", o.a.k, *o.a.p, o.z, go.a.k, *go.a.p, go.z, p.o.a.k, *p.o.a.p, p.o.z, p.w);
  std::printf("%d %d %d | %d %d %d %d %d\n", t.a.k, *t.a.p, t.z, q.r[0].k, *q.r[0].p, q.r[1].k, *q.r[1].p, q.n);
  std::printf("%d\n", oc.sum());
  return 0;
}
