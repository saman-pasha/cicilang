// ... and what writes through such an auto (1.6.218)
struct S { int x; void g(); };
struct B { S v; int a[2]; S *p; mutable S m; void t() const { auto *q = &v; q->x = 1; auto r = &a[0]; *r = 2; auto s = a; s[1] = 3; auto u = p; u->x = 4; auto *w = &p; (*w)->x = 5; auto y = v; y.x = 6; auto *z = &m; z->x = 7; auto k = &p->x; *k = 8; } };
