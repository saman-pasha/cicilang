#include <stdio.h>
#include <stddef.h>
int x; int arr[3]; void f(void); typedef struct N { struct N *next; const char *s; int v; void (*fp)(void); } N; extern N n2; _Bool b = &x, b2 = "s", b3 = arr, b4 = 0, b5 = (_Bool) 2;
N n1 = { &n2, "a", 1, f }; N n2 = { &n1, 0, 2, NULL }; N ns[] = { { .s = "q", .fp = &f }, &n1, "r", 3, 0, { (N *) 0, NULL } };
int *ps[] = { &x, arr, &arr[1], arr + 2, 0, NULL, (int *) 4 }; const int *cp = &x; void *vp = &x; const void *cvp = arr; int *vq = (void *) 0; char s2[2][3] = { "ab", "cd" }; const char *ss[2][2] = { "a", "b", { "c", "d" } };
int (*pa)[3] = &arr; int m[2][2] = { 1, 2, 3, 4 }; union U { int *p; long l; } u = { arr }, u2 = { .l = 5 }; ptrdiff_t off = offsetof(N, v); long as = (long) &x; unsigned char us[] = "x"; double d = 1; float fl = 'a'; int i = 2.5; enum E { A, B } e = B, ea[2] = { A, B }; struct { int k : 3; int *q; } bf = { 1, &x };
void f(void) { static N s = { &n1, "z", 4, f }; static int *q = arr, *r[2] = { &x }; static const char *names[] = { "u", "v" }; printf("%s %d %d %s\n", s.s, s.v, *q + (r[1] == 0), names[1]); }
int main(void) { n1.fp(); printf("%d%d%d%d%d %d %s %s %d %d %ld %d %d %g\n", b, b2, b3, b4, b5, n1.next->v, ns[0].s, ns[1].s, ns[1].v, m[1][1], (long) off, u.p == arr, i, fl); return 0; }
