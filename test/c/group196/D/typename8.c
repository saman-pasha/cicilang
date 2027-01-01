// the parameter of a record in a passed argument's note (1.6.196)
struct item { int id; };
static void show(struct item it) { }
void show2(int a, struct item it);
int f(int s, int *p, struct item *l) { show(l); show2(1, l); show2(l, *l); show2(1, 2); show(3.5); return 0; }
