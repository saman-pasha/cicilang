extern "C" int printf(const char *, ...);
union { struct { struct { int a; int f() { return a; } } d; } in; } nest = { { { 44 } } };
union U1 { struct { struct { int a; int f() { return a; } } d; } in; } un = { { { 45 } } }, *up = &un;
struct S { union { struct { struct { int a; int f() { return a; } } d; } in; long l; } u; int k; } s = { { { { 46 } } }, 47 };
union V { struct In { int a, b; } in; long l; } v = { { 1, 2 } };
union W { struct In { int a, b; int f() const { return a + b; } } in; long l; } w = { { 1, 2 } };
int main() {
  union { struct { struct { int a; int f() { return a; } } d; } in; } ln = { { { 48 } } }; union LW { struct In { int a, b; int f() const { return a + b; } } in; long l; } lw = { { 3, 4 } };
  auto n2 = nest; auto u2 = un; n2.in.d.a = 1; V v2 = { { 5, 6 } }; W w2 = w; w2 = { { 7, 8 } }; V::In vi = { 9, 1 }; W::In wi = { 9, 2 };
  printf("%d %d %d %d %d %d %d %d\n", nest.in.d.f(), un.in.d.f(), up->in.d.f(), s.u.in.d.f(), s.k, v.in.b, w.in.f(), ln.in.d.f());
  printf("%d %d %d %d %d %d %d %d %d\n", lw.in.f(), n2.in.d.f(), u2.in.d.f(), v2.in.a, w2.in.f(), vi.a, wi.f(), (int) sizeof(U1), (int) sizeof(W));
}
