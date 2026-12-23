int f(int) __asm__("abs"); int &g(int *, const int &) __asm__("foo"); int k(int) asm("atoi_x"); int k(int a) { return a + 1; } extern "C" int atoi_x(int);
extern "C" int *foo(int *p, const int *q) { *p = *q; return p; }
int main() { int a = 3, b = 4; return f(-3) + g(&a, b) + atoi_x(5); }
