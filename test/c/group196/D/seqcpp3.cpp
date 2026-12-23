int g(int i) { return (i = i++) + 1; }
struct S { int m; S(int i) : m(i++ + i) {} int f(int i) { return i++ - i; } int d = 0; };
int t = 0; int u = t++ + t;
int h(int i) { for (i++; i++ + i < 3; i = i++ + 1) ; while (i++ + i) return 1; if (int k = i++ + i) return k; return i++ * i++; }
