#define EI(c, m) __attribute__((enable_if(c, m)))
int only(int x) EI(x > 0, "positive only") { return x; }
int ok(int x) EI(x == x, "same");
int two(int x, int y) EI(x < y, "ordered") EI(y > 1, "big");
int main(void) { int z = 9; only(-3); only(z); only(5); two(1, 2); two(3, 2); two(0, 1); int (*p)(int) = only; return p != 0; }
