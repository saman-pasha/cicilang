/* arithmetic on a null pointer and casts between function types (1.6.214; -Wextra) */
#include <stddef.h>
struct S { int a; }; enum E1 { A1 };
void f(char *p, int i, long l, unsigned u, int *ip, const char *cp) {
  extern void u1(const void *, ...); extern void u2(long, ...);
  u1((char *)0 + i); u1((char *)0 + l); u1((char *)0 + 5); u1((int *)0 + i);
  u1((char *)NULL + l); u1(i + (char *)0); u1((char *)0 - l); u1((char *)0 + 0); u1((void *)0 + l);
  u1(&((char *)0)[i]); u1((const char *)0 + l); u1((int *)0 - 1); u1((struct S *)0 + 1);
  u2(p - (char *)0); u2((char *)0 - p); u2(&((struct S *)0)->a - (int *)0); u2((char *)&((struct S *)0)->a - (char *)0);
  u2((char *)0 - (char *)0);
  (void)ip; (void)cp; (void)u; }
typedef void (*V)(void); typedef void (*VI)(int); typedef void (*VU)(unsigned); typedef void (*VL)(long); typedef void (*VP)(int *); typedef void (*VC)(char *); typedef int (*I)(void); typedef void (*VE)(int, ...); typedef void (*VN)(); typedef void (*VII)(int, int); typedef void (*VS)(short); typedef float (*FF)(float); typedef double (*DD)(double); typedef void (*ST)(struct S); typedef char *(*RP)(void); typedef void *(*RV)(void); typedef void (*VEN)(enum E1); typedef long (*L)(void);
void g(V v, VI vi, VU vu, VL vl, VP vp, I ii, VE ve, VN vn, VII vii, VS vs, FF ff, ST st, RP rp, VEN ven) {
  (void)(VI)v; (void)(V)vi; (void)(VU)vi; (void)(VL)vi; (void)(VC)vp; (void)(VI)vp; 
  (void)(I)v; (void)(VI)ve; (void)(VE)vi; (void)(VI)vn; (void)(VN)vi; (void)(VII)vi;
  (void)(VS)vi; (void)(DD)ff; (void)(VI)st; (void)(RV)rp; (void)(L)ii; (void)(I)rp;
  (void)(VI)ven; (void)(void *)vi; (void)(VI)(void *)v; (void)(VI)g; (void)(VL)&g; (void)(VI)(V)g; (void)(V)ii; (void)(VII)ve;
  VL q = (VL)vi; q(1); (void)vu; (void)vl; (void)vii; (void)vs; }
