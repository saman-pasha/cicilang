struct S { int l; struct S *nx; int a[2]; }; void ex(int *); struct S mk(struct S);
void a1(struct S s, struct S *p) { s = s->nx; }
void a2(struct S s, struct S *p) { int *q = s->l; ex(s->l); ex(&s->l); s->l = 3; s->l++; s->l += 1; (void)&s->l; }
int *a3(struct S s, struct S *p) { if (s->l == p) return s->l; p = s->nx->nx; p = s->nx.nx; return 0; }
int a4(struct S s, struct S *p) { return p.l + s->l + p.nx.l + mk(s)->l + (*p)->l + p[0]->l + s->nope; }
void a5(struct S s, struct S *p) { for (s = *p; s; s = s->nx) ; while (s->l = p) ; mk(s->nx); mk(p.nx); s->nx = 3; *s->nx = 4; s->nx->l = p; s->a[0] = p; }
