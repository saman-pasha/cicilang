/* ... beside qualifiers and storage words, and a pointer's (1.6.196) */
int m(int a, const d);
int n(int a, register e) { return a + e; }
int o(int a, const);
int p(int a, *c) { return *c; }
int q(int a, volatile *c, const *const d);
int r(int, const, ...);
int (*s[2])(int a, b[2], const c[]);
int t(const);
int u(const a);
int v(register a, int b);
int w(*a);
int x(int a, inline b);
int y(int a, static b);
int main(void) { return zz; }
