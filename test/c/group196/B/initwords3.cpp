// the items of a static member's list, and a member's own (1.6.196)
struct S { int a[2] = { 1, (2, 3) }; int b = (4, 5); static constexpr int c[2] = { 1 << 2 + 1, 7 }; };
struct T { int a[3] = { 1 + 2 ? 3 : 4, 1 << 2 + 1,
  (1, 2) }; };
struct S2 { int a[2] = { 1, (2, 3) }; int b = (4, 5); };
struct T2 { int a[3] = { 1 + 2 ? 3 : 4, 1 << 2 + 1,
  (1, 2) }; };
struct U { static const int c = (1, 2); int k[2]; };
U u = { { 1, (2, 3) } };
int main() { S2 s; T2 t; return s.a[0] + t.a[1]; }
