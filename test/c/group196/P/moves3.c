/* ... where a place is packed, under-aligned, over-aligned, volatile, in a segment, or its own source */
#define _GNU_SOURCE
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/syscall.h>
#ifdef __x86_64__
#include <asm/prctl.h>
#endif
struct S { int id; char name[60]; double d[6]; };
struct __attribute__((packed)) P { char a; struct S s; short z; struct S t[2]; };
typedef struct S S1 __attribute__((aligned(1)));
struct Al { _Alignas(64) char c[70]; int n; };
struct Fl { long n; char tail[]; };
struct Bits { unsigned a : 5; long b : 40; char c[30]; };
union T { struct S s; struct { int pad; struct S in; } deep; };
static int seen(volatile struct S *v) { struct S x = *v; *v = x; return x.id; }
static struct Al al(int i) { struct Al a = { "aligned", i }; return a; }
static int n_al(struct Al a) { return ((unsigned long) &a & 63) == 0 ? a.n : -1; }
_Atomic struct { long a, b; } at;
int main(void) {
    struct S s = { 5, "five", { .5 } };
#ifdef __x86_64__
    if (syscall(SYS_arch_prctl, ARCH_SET_GS, &s) == 0) { struct S t = *(__seg_gs struct S *) 0; t.id++; *(__seg_gs struct S *) 0 = t; }
#else
    s.id++;
#endif
    printf("%d %s\n", s.id, s.name);
    struct P p = { 1, s, 2, { s, s } }; p.t[1].id = 9; p.t[0] = p.t[1]; p.s = p.t[0]; struct P q = p; struct S u = q.s; printf("%d %d %d %d\n", q.s.id, q.t[0].id, u.id, q.z);
    char raw[sizeof(struct S) + 3]; S1 *up = (S1 *) (raw + 1); *up = s; up->id = 12; struct S v = *up; printf("%d %s\n", v.id, v.name);
    struct Al a = al(3), b = a; b.n = 4; a = b; printf("%d %d %d %s\n", a.n, n_al(a), n_al(al(7)), b.c);
    struct Bits x = { 17, -5, "bits" }, y = x; y.b++; x = y; printf("%u %ld %s\n", x.a, (long) x.b, x.c);
    union T k = { .s = s }; k.deep.in = s; union T m = k; m = m; printf("%d %d\n", m.deep.in.id, seen(&s));
    struct S row[3] = { s }, *w = row; w++; *w = *(row[0].id ? row : w); w[1] = w[0]; *w = *w; printf("%d %d %d\n", row[0].id, row[1].id, row[2].id);
    struct S e = (s.id++, s), f = s.id ? e : (struct S) { 1 }; struct S h = 0 ? f : e.id > 100 ? f : s; printf("%d %d %d\n", e.id, f.id, h.id);
    switch (e.id) { case 7: { struct S i = f; f = h; h = i; } } for (struct S i = e; i.id < 9; f = i) i.id++;
    printf("%d %d\n", f.id, h.id);
    return 0;
}
