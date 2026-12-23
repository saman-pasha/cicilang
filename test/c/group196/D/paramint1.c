/* a parameter with no type, clang's implicit int, each of them and the list going on (1.6.196) */
int f(int a, b);
int g(int a, b) { return a + b; }
int h(int a, b, char c, d) { return a + b + c + d; }
int k(int, b);
int m(int a, const b);
int (*fp)(int, q);
struct S { int (*cb)(int x, y); };
int main(void) { return zz + g(1, 2); }
