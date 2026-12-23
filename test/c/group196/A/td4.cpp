// ... and what C++ takes beside them (1.6.203)
#include <vector>
#include <cstddef>
#include <cstdio>
using T = struct u { int x; }; typedef struct { int k; } V; T t = { 3 };
template<class X> using P = X *; template<class X> struct bx { X x; };
enum E2 : int { Q };
struct S { int a; struct I { int b; } i; static struct St { int c; } st; }; S::St S::st = { 5 };
struct S mk(struct S s, enum E2);
struct S mk(struct S s, enum E2 e) { s.a += e; return s; }
int main() { typedef struct td { int a; } TD; TD q{ 1 }; bx<struct S> b{ { 1, { 2 } } }; std::vector<struct S> v; v.push_back(mk(b.x, Q)); struct loc { int z; } w = { 4 }; struct { int y; } n = { 6 };
  for (struct { int i; } c = { 0 }; c.i < 2; c.i++) n.y++; printf("%d\n", (int)(sizeof(struct S) + ((struct S *)0 == 0) + q.a + t.x + v[0].i.b + w.z + n.y + S::st.c + sizeof(V))); return 0; }
