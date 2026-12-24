int two(const char *);
int two(double, int);
struct S { int m(int); int m(const char *, int); };
int k(S s) { 
  two("a", 3, 4);
  s.m(2.5, 1);
  return 0; }
