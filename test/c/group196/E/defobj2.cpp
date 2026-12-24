extern "C" int printf(const char *, ...);
struct A { struct B { int a; int f() { return a; } } in; } nest = { { 44 } }, narr[2] = { { { 1 } }, { { 2 } } }, *np = &narr[1];
struct A2 { union B { int a; int f() { return a + 1; } } in; } nest2 = { { 44 } };
struct A3 { struct B { int a; int f() { return a + 2; } }; B in; } nest3 = { { 44 } };
struct A4 { struct B { int a; int f() const { return a + 3; } }; B in[2]; } const nest4 = { { { 44 }, { 45 } } };
union U1 { struct { struct { int a; int f() { return a; } } d; } in; } un = { { { 44 } } };
static struct { struct In { int a; int f() { return a * 2; } } in; } s2 = { { 3 } };
namespace n { struct A { struct B { int a; int g() { return a * 3; } } in; } nest = { { 5 } }; int h() { return nest.in.g(); } }
struct A5 { struct { int a; int f() { return a; } } in; } nest5 = { { 12 } };
int main() {
  printf("%d %d %d %d %d\n", nest.in.f(), narr[1].in.f(), np->in.f(), nest2.in.f(), nest3.in.f());
  printf("%d %d %d %d %d %d\n", nest4.in[1].f(), un.in.d.f(), s2.in.f(), n::nest.in.g(), n::h(), nest5.in.f());
  struct LA { struct B { int a; int f() { return a; } } in; } lnest = { { 44 } }; struct LA3 { struct B { int a; int f() { return a + 2; } }; B in; } lnest3 = { { 44 } };
  auto x = nest; auto y = lnest; auto z = nest3; x.in.a = 9; printf("%d %d %d %d %d\n", lnest.in.f(), lnest3.in.f(), x.in.f(), y.in.f(), z.in.f());
}
