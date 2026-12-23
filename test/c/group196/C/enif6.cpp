#define EI(c, m) __attribute__((enable_if(c, m)))
int only(int x) EI(x > 0, "positive only") { return x; }
int two(int x, int y) EI(x < y, "ordered") EI(y > 1, "big");
int two(const char *);
struct S { int m(int x) EI(x == 1, "one"); int m(int x, int y) EI(x == y, "same"); };
int main() { int z = 9; S s; only(-3); only(z); 
  only(5); 
  two(3, 2);
  two(0, 1);
  s.m(3);
  s.m(1, 2);
  int (*p)(int) = only; return p != 0; }
