// the address of a call's value, once (1.6.214)
typedef struct node { int k; } node; node *find(node *, int); node val(int);
int a1(node *l) { node *f = &find(l, 3); return f->k; }
int a2(node *l) { node *f; f = &find(l, 3); return f->k; }
int a3(node *l) { node *f = &val(3); f = &val(3); int k = &val(1).k; return f->k + k; }
int a4(int n) { int *p = &n++; int *q = &(n + 1); int *r = &3; p = &(n + 1); return *&(n + 1); }
int a5(int n, char *s) { const node *c = 0; float *b = &(n ? n : 3); find(&find(0, 1), 2); return *b; }
