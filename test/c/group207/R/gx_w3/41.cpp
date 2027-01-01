namespace n { struct C; struct B { C *c; B *n; C *a[2]; C &r; }; class K { public: B b; C *k; };
int h(B &b, B *p, K &k) { return
 b.n->c->x
 + p->a[1]->x
 + p->r.x
 + (*p).c->x
 + k.b.c->x
 + k.k->x
 + (&b)->c->x
 + (*b.c).x
 ; }
struct C { int x; }; }
int main() { }
