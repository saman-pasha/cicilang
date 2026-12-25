struct item { int id; }; typedef struct item item; struct un { int a; };
typedef struct node node; struct node { node *n; int v; };
int f(item *p, int un) { item v = *p; node w = { 0, un }; struct un x = { 1 }; return v.id + w.v * un + x.a; }
int main(void) { typedef struct un un; un y = { 3 }; item v = { 1 }; int item = 2; int z = item * y.a; return f(&v, z) - 14; }
