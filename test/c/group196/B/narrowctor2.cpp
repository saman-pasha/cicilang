struct Q { Q(char, char); Q(char); }; struct P { char c; int k; };
struct R1 { P p; R1(int n) : p{ n, 1 } {} };
struct R2 { P p{ 1.0, 1 }; };
struct R3 { Q q; R3(int n) : q{ n, 'a' } {} };
struct N { P p; int j; }; struct R4 { N n; R4(int k) : n{ { k, 1 }, 2 } {} };
struct R5 { int a[2]; R5(int k, double d) : a{ k, d } {} };
struct B1 { B1(char); }; struct R6 : B1 { R6(int n) : B1{ n } {} };
struct R7 : P { R7(int n) : P{ n, 2 } {} };
void f(int n) { Q d[2] = { { n, 'a' }, { 'b', 'c' } }; }
struct R8 { P p{ 'a', 1 }; Q q{ 'a' }; R8(int) {} };
