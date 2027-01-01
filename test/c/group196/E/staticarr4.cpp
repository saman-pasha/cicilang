extern "C" int printf(const char *, ...);
int two() { return 2; }
struct P { int x, y; }; struct R { static inline P ps[2] = {{1, 2}, {3, two()}}; static inline P q = {two(), 1}; static inline int w[2] = {two(), 5}; static inline int z[2][2] = {{1, two()}, {two()}}; static inline const char *n[2] = {"a", "b"}; static inline double f[] = {1, 2.5, 3}; };
int main() { printf("%d %d %d %d %s %g %d\n", R::ps[1].y, R::q.x, R::w[0], R::z[1][0], R::n[1], R::f[1], (int)sizeof(R::f)); }
