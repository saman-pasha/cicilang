// a declaration where a statement stands (1.6.204)
int f(int n) { if (n) int z = 1; while (n-- > 3) int q = 2; for (;n < 0;) int r = 3; if (n) struct s { int a; } v = { 1 }; else int k = 5; do typedef int T; while (n > 100); switch (n) case 2: int w; return n; }
int g(int n) { if (n) { goto l; } l: int m = 3; if (n) using U = int; if (n) static_assert(true); return m; }
int main() { return f(3) == 2 && g(1) == 3 ? 0 : 1; }
