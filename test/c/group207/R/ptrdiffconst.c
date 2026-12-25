/* the difference of two pointers that are parts of const objects, an integer (1.6.218) */
typedef struct rit { int *at; int n; int a[4]; } rit;
long s1(rit *a, rit *b) { return b->at - a->at; }
long s2(const rit *a, const rit *b) { return b->at - a->at; }
long s4(const rit *a) { return a->at - a->a; }
long s5(const rit a, rit b) { long k = a.at - b.at; return k; }
long s7(const rit *a, int *p) { return p - a->at; }
int *s6(const rit *a) { return a->at + a->n; }
int main(void) { int v[4]; rit p = { v, 1 }, q = { v + 3, 1 }; return !(s1(&p, &q) == 3 && s2(&p, &q) == 3 && s5(q, p) == 3 && s7(&p, v + 2) == 2 && s6(&p) == v + 1); }
