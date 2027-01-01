// a conditional's arms
#include <cstdio>
struct S { int a; unsigned long me; S(int x) : a(x), me((unsigned long) this) { printf("c%d ", x); } S(const S &o) : a(o.a), me((unsigned long) this) { printf("copy "); } ~S() { printf("%sd%d ", me == (unsigned long) this ? "" : "BAD", a); } }; S mk(int k) { return S(k); }
int c = 1; S f() { return c ? mk(20) : S(21); }
int main() { S a = c ? mk(1) : mk(2); S b(c ? mk(3) : S(4)); S d = f(); static S e = c ? mk(5) : mk(6); S *p = new S(c ? mk(7) : mk(8)); delete p; const S &r = c ? mk(9) : mk(10); S arr[2] = {c ? mk(11) : mk(12), mk(13)}; printf("| "); }
