__attribute__((naked)) int f(int x) { __asm__("ret"); }
__attribute__((naked)) int g(int x) { return x; }
__attribute__((naked)) void h(void) { int a = 1; }
__attribute__((naked)) void k(int p) { __asm__("ret" : : "r"(p)); }
int m(int x)
    __attribute__((naked));
int m(int x) { x++; }
[[gnu::naked]] int n(int x) { ; __asm__("ret"); }
