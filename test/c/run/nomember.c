// C's member declarations that declare nothing (1.6.123; C17 6.7.2.1/2 asks for a declarator, clang takes each with its
// warning `declaration does not declare anything'): type words alone, and a struct, a union and an enumeration with a tag
// and no declarator, among a struct's members. None is a member: the sizes and the offsets are those of the members that
// stand; the tags and the enumerators are the enclosing scope's, used after the struct as a file's are.
#include <stdio.h>
#include <stddef.h>
struct U { int a; struct V { int q; long r; }; enum K { K1 = 5, K2 }; union W { int i; float f; }; int; long b; };
struct X { struct { int m; }; int; int n; };
struct M {
  char c;
  long;
  struct In { double d; };
  char e;
};
union N { int i; struct Tail { char t[3]; }; char c; };
int garr[K2];
enum { QV = sizeof(struct V), QW = sizeof(union W) };
static int which(int k) { switch (k) { case K1: return 1; case K2: return 2; } return 0; }
static int local(void) {
  struct L {
    int x;
    int;
    enum LK { LK1 = 40 };
  } l = {2};
  return l.x + LK1;
}
int main(void) {
  struct U u = {4, 9}; struct V v = {1, 2}; union W w; w.i = 3; struct X x = {{7}, 8};
  struct M m = {'a', 'b'}; struct In in = {1.5}; union N n; n.i = 65; struct Tail tl = {"hi"};
  printf("%d %ld %d %ld %d %d\n", u.a, u.b, v.q, v.r, w.i, K2);
  printf("%zu %zu %zu %zu %zu\n", sizeof(struct U), sizeof(struct X), sizeof(struct M), sizeof(union N), sizeof(garr));
  printf("%zu %zu %zu %zu\n", offsetof(struct U, b), offsetof(struct X, n), offsetof(struct M, e), sizeof(struct In));
  printf("%d %d %d %d %c%c %g %c %s\n", x.m, x.n, (int)QV, (int)QW, m.c, m.e, in.d, n.c, tl.t);
  printf("%d %d %d\n", which(K1), which(K2), local());
  return 0;
}
