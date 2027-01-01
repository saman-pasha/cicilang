#include <stdio.h>
struct S { char h[4]; char t[8]; int n[3]; };
struct F { int k; char fl[]; };
struct G { int k; char tr[4]; };
extern char ext[]; extern char ext2[10]; char glob[12]; static struct S gs[3];
char ext[5]; char ext2[10];
int g(int c, char *p, struct S *sp, struct G *gp, struct F *fp, char arr[8]) {
 char b[7]; struct S s; struct S *q = &s; char *r = b; char v[c + 3]; int two[2][5];
 printf("%zd %zd %zd %zd\n", __builtin_object_size(p, 0), __builtin_object_size(sp->h, 1), __builtin_object_size(sp->t, 0), __builtin_object_size(arr, 0));
 printf("%zd %zd %zd %zd\n", __builtin_object_size(gp->tr, 1), __builtin_object_size(fp->fl, 1), __builtin_object_size(q->h, 1), __builtin_object_size(q->h, 0));
 printf("%zd %zd %zd %zd\n", __builtin_object_size(r, 0), __builtin_object_size(v, 0), __builtin_object_size(&two[1][2], 0), __builtin_object_size(&two[1][2], 1));
 printf("%zd %zd %zd %zd\n", __builtin_object_size(ext, 0), __builtin_object_size(ext2 + 3, 0), __builtin_object_size(&glob[12], 0), __builtin_object_size(&glob[13], 0));
 printf("%zd %zd %zd %zd\n", __builtin_object_size(&gs[1].t[2], 0), __builtin_object_size(&gs[1].t[2], 1), __builtin_object_size(gs + 1, 1), __builtin_object_size(&gs[2].n[1], 3));
 printf("%zd %zd %zd %zd\n", __builtin_object_size("hello", 0), __builtin_object_size("hello" + 2, 0), __builtin_object_size(&s.n[c], 0), __builtin_object_size(&b[c], 1));
 printf("%zd %zd %zd %zd\n", __builtin_object_size(p, 2), __builtin_object_size(sp->h, 3), __builtin_object_size(&s, 2), __builtin_object_size((char *)&s + 1, 2));
 printf("%zd %zd %zd\n", __builtin_object_size(&sp->n[1], 1), __builtin_object_size(&sp->n[1], 3), __builtin_object_size(&(&s)->t, 1));
 return 0; }
int main(void) { static struct S a; static struct { struct G g; } gg; static union { struct F f; char z[9]; } ff; return g(1, a.h, &a, &gg.g, &ff.f, a.t); }
