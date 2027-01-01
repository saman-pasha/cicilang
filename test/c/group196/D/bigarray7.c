// a bound past 64 bits (1.6.196)
int a1[70000000000000000000];
int f(void) { int b[70000000000000000000]; return sizeof(b) > 0; }
struct S { char c[99999999999999999999999]; };
