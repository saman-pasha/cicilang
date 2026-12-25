// two definitions that differ in their result alone (1.6.214; [over.dcl]/2)
int f(void) { return 0; }
void f() {}
int g() { return 0; }
void g() {}
int h(); long h() { return 1; }
struct S { int m() { return 1; } void m() {} };
typedef int I; I t1() { return 1; } int t1() { return 2; }
auto a1() { return 1; } int a1() { return 1; }
const int c1() { return 1; } int c1() { return 1; }
