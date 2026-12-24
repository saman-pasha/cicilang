/* a tag that a parameter list declares (1.6.196; C17 6.2.1/4) */
#include <stdio.h>
#include "visib1.h"
void f(struct S *a, struct S *b);
void g(struct S *a);
void h(void (*cb)(struct Q *), struct Q *q);
void h2(struct R *q, void (*cb)(struct R *));
void t(struct T { struct U *u; } *p);
void an(struct { int a; } *p);
struct W; void w(struct W *);
struct X *gx; void x(struct X *);
struct Y *y0(struct Y *);
typedef struct Z1 Z; void z(struct Z1 *);
int sz = sizeof(struct V *); void v(struct V *);
struct M { void (*m)(struct M *, struct N *); struct N2 *n; }; void n(struct N2 *);
int body(void) {
  struct L *l; return l != 0;
}
void after(struct L *);
void tm(struct tm *, struct timeval *, struct _IO_FILE *);
int def(struct D1 *p) { return p != 0; }
typedef void (*FP)(struct D2 *);
extern int arr[sizeof(struct D3 { int a; })]; void d3(struct D3 *);
struct S;
void f2(struct S *a,
  union UU *b,
  struct VV *c);
void q(const struct K1 *a, enum K2 *b);
__attribute__((unused)) static void at(struct __attribute__((packed)) K3 { int a; } *p) { }
struct HS { int a; }; void hb(struct HS *p); struct Own; void ho(struct Own *p); void hd(struct HD *p);
int sz2 = sizeof(struct V2 *);
void v2(struct V2 *);
