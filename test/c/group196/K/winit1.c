struct P { int x, y; struct { int a, b; } in; };
int glob[2][2] = {1, 2, 3, 4};
struct P p1 = {1}, p2 = {1, 2}, p3 = {0}, p4 = {.x = 1}, p5 = {1, 2, 3, 4}, p6 = {}, pa[2] = {{1}, {2, 3, {4, 5}}}, p7 = {1, 2, 3};
struct Q { const char *n; int v; char b[4]; } t[] = {
  { "a", 1, "xy" },
  { "b",
    2 },
  { "c" },
  { .n = "d" },
  { "e", 3, 'x', 'y' }, "f", 4, "zz",
};
struct One { struct { int a, b; } s; } o = { 1, 2 }; struct One o2 = { 1 };
union U { int i; float f; } u = { 1 }; struct BF { int a : 3; int : 2; int b : 4; } bf = { 1, 2 }, bf2 = { 1 };
struct Fl { int n; int d[]; } fl = { 1 };
int f(struct P q) { struct P z = {1}; struct P w = q; struct P arr[2] = {q, z}; int m[2][3] = {{1}, 2, 3}; char s[2][4] = {"ab", "c"}; return z.x + w.x + arr[0].x + m[0][0] + s[0][0]; }
