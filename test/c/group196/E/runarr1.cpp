extern "C" int printf(const char *, ...);
int two() { return 2; } struct P { int x, y; };
int z[2][2] = {{1, two()}, {two()}}; int y[2][3] = {1, two(), 3, 4}; double d[2][2] = {{two() / 4.0}, {1, 2}}; P p[2][2] = {{{1, two()}, {3}}, {{two(), 5}}}; const char *s[2][2] = {{"a", two() > 1 ? "b" : "c"}, {"d"}}; struct A { int v[2][2]; int w; } a = {{{1, two()}, {3}}, two()}; int one[] = {two(), 3}; int zz[][2] = {{two()}, {1, 2}, {3}};
int main() { static int l[2][2] = {{1, two()}, {two()}}; printf("%d %d %d %d %g %g\n", z[0][1], z[1][0], z[1][1], y[1][0], d[0][0], d[1][1]); printf("%d %d %d %s %s %d %d %d\n", p[0][0].y, p[1][0].x, p[1][1].x, s[0][1], s[1][0], a.v[0][1], a.v[1][0], a.w); printf("%d %d %d %d\n", l[1][0], one[0], (int)sizeof(zz), zz[2][0]); }
