// a function whose result is a record defined in a block (1.6.214)
struct S { int a; } s; enum E { A };
int f1(int n) {
 struct S f2(void) { return s; }
 struct S *f3(void) { return &s; }
 const struct S f4(int k) { return s; }
 enum E f5(void) { return A; }
 struct S t = s; struct T { int k; } v; { return zz; } }
