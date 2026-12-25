struct N { int k; }; union U { int a; };
struct N g = 1;
union U u = 2;
struct N h = "x"; struct N k = {3}; struct N ka[2] = {1, 2};
struct N *p = &g; struct N l = {.k = 4}; struct N m = (struct N) {5};
void f(void) { static struct N s = 1; struct N x = 1; }
static struct N s2 = 1.5;
struct O { struct N n; int j; } o = {1, 2}; struct O o2 = {g, 1};
