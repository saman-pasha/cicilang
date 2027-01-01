extern "C" int printf(const char *, ...);
struct P { int x, y[2]; }; extern const char *n[2]; extern int *q[4]; extern int *lone; extern double r[2]; extern const char *const *pp; extern struct T { const char *n; int k; int *q; } tab[2]; extern int *grid[2][2];
int early() { return (n[1] != nullptr) + 2 * (q[2] != nullptr) + 4 * (lone != nullptr) + 8 * (r[0] != 0) + 16 * (pp != nullptr) + 32 * (tab[1].q != nullptr) + 64 * (grid[1][0] != nullptr); } int e = early();
const char a[] = "xy", b[] = "pq"; int v = 3, w[3] = {1, 2, 4}; P p = {1, {2, 3}}; constexpr double pi = 3.5; const char *n[2] = {a, b}; int *q[4] = {&v, w, w + 1, &w[2]}; int *lone = &p.y[1]; double r[2] = {pi, 1}; const char *const *pp = &n[1]; T tab[2] = {{a, 1, &v}, {b, 2, p.y + 1}}; int *grid[2][2] = {{&v}, {w + 2, &p.x}};
int f() { static const char *const m[] = {a, b + 1}; static int s[2] = {4, 5}; static int *z[] = {s, &s[1], w}; return m[1][0] + *z[1] + z[2][1]; }
int main() { printf("%d %d %s %d %d %d %s %d %d\n", e, f(), n[1], *q[2] + *q[3], *lone, (int)(r[0] * 2), *pp, *tab[1].q, *grid[1][0] + *grid[1][1]); }
