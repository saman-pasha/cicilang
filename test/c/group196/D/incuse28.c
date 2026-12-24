struct S; union U; int g(); extern struct S es; void fi(int, struct S *, ...); typedef int I;
int f1(struct S *p, int i) { return *p; }
int f2(struct S *p, int i) { int k = *p; i = *p; return i ? *p : es; }
int f3(struct S *p, int i) { switch (*p) { case 1: return 1; } fi(*p, p); fi(1, p, *p); fi(1, *p); return 0; }
int f4(struct S *p, int i) { char *c = es; I j = es; const int m = *p; double d; d = es; i += *p; return i; }
int *f5(struct S *p, int i) { union U *u; union U v = es; *u = es; switch (p->k) { case 1: return 0; } return es; }
void f6(struct S *p, int i) { return *p; }
int f7(struct S *p, int i) { switch (*p) { case 1: ; case 1: ; } return p[1]; }
int main(void) { return 0; }
