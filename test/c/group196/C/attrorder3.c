__attribute__((unsed))
int f(int a) __attribute__((unused)) { int c; char x = 300; return a / 0; }
int
 b __attribute__((noinline)), c1 = 1,
 c __attribute__((alias(1)));
int main(void) { __attribute__((cold))
 int x
 __attribute__((section(1)));
 return f(1); }
