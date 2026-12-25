struct S { int n; int a[]; };
int f1(void) { struct S s = { 1, { 2 } }; return s.n; }
int f2(void) { struct S s = { 1 }; return s.n; }
int f3(void) { struct S s = { .a = { 1, 2 } }; return s.n; }
int f4(void) { struct S s = { 1, 2 }; return s.n; }
int f5(void) { struct S s = { 1, { } }; return s.n; }
int f6(void) { static struct S s = { 1, { 2 } }; return s.n; }
struct C { int n; char a[]; };
int f7(void) { struct C s = { 1, "ab" }; return s.n; }
int f8(void) { return ((struct S){ 1, { 2 } }).n; }
struct D { int x; struct S s; };
int f9(void) { struct D d = { 1, { 2, { 3 } } }; return d.x; }
struct D gd = { 1, { 2, { 3 } } };
struct S ga[1] = { { 1, { 2 } } };
