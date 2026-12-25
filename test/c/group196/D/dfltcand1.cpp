int g(int a, int b = 2);
int g(int a, int b);
int g(int a, int b) { return a + b; }
int k(int a = 1, int b = 2, int c = 3);
struct S { int m(int a, int b = 3); };
int S::m(int a, int b) { return a; }
int h() { return g(); }
int h2() { return k(1, 2, 3, 4); }
int h4() { return g(1, 2, 3); }
