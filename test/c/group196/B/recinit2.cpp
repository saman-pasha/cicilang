#include <stdio.h>
struct S { int a; int b; };
struct O { S s; int z; };
struct P { S s[2]; union { int q; char r; }; };
struct D : S { int d; };
O o = {4, 5, 3};
P p = {{{1, 2}, 3, 4}, {9}};
P p2 = {1, 2, 3, 4, 9};
S arr[3] = {1, 2, 3, 4};
D d = {{1, 2}, 3};
D d2 = {1, 2, 3};
S s2 = S{4, 5};
S s3 = s2;
S s4 = {.a = 4, .b = 7};
enum En { one = 1 };
struct W { double d; char c[4]; En e; const char *t; };
W w = {1, 'a', 'b', 0, 0, one, "txt"};
W ws[2] = {{1.5, "abc", one, "t"}, {2, {'x'}, one, nullptr}};
int main() {
  static O so = {4, 5, 3};
  static S ss = {7};
  static S sa[2] = {1, 2, 3};
  printf("%d %d %d\n", o.s.a, o.s.b, o.z);
  printf("%d %d %d %d %d\n", p.s[0].a, p.s[0].b, p.s[1].a, p.s[1].b, p.q);
  printf("%d %d %d %d %d\n", p2.s[0].a, p2.s[0].b, p2.s[1].a, p2.s[1].b, p2.q);
  printf("%d %d %d %d\n", arr[0].a, arr[0].b, arr[1].b, arr[2].a);
  printf("%d %d %d %d\n", d.a, d.b, d.d, d2.d);
  printf("%d %d %d\n", s2.a, s3.b, s4.b);
  printf("%g %s %d %s\n", w.d, w.c, w.e, w.t);
  printf("%g %s %d %s\n", ws[0].d, ws[1].c, ws[1].e, ws[0].t);
  printf("%d %d %d\n", so.z, ss.a, sa[1].a);
  return 0;
}
