struct S; union U; int g(); extern struct S h(void); extern struct S es; typedef struct S ST;
int f1(struct S *p, struct S **pp, int i) { return p->a; }
int f2(struct S *p, struct S **pp, int i) { return (*p).a; }
int f3(struct S *p, struct S **pp, int i) { return sizeof(*p) + _Alignof(ST) + sizeof(union U); }
int f4(struct S *p, struct S **pp, int i) { p += 1; p[i]; i[p]; p - 1; p - p; ++p; p++; return p - *pp; }
int f5(struct S *p, struct S **pp, int i) { es = es; *p = es; h(); (void) h(); return i ? *p : es; }
int f6(struct S *p, struct S **pp, int i) { int r = __builtin_offsetof(struct S, a); r = (*pp)->a; r = (struct S){1}; return r; }
int f7(struct S *p, struct S **pp, int i) { struct S v; struct S w = *p; es; *p; if (*p) return 1; return *p; }
int f8(struct S *p, int i) { for (p = 0; p < p + 1; p++) i++; int k = ({ p->z; }); switch (*p) { case 1: ; } do i++; while (p->m); return i && p->q; }
struct S f9(struct S *p) { return *p; }
void fa(struct S a, struct S *p) { fa(*p, p); &*p; (struct S) 3; int x[sizeof(struct S)]; void *v = &p[1]; v = &p[0]; }
int main(void) { return 0; }
