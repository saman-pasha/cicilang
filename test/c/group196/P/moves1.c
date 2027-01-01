/* a record moved whole in each form: an initialization, an assignment and its value, a conditional, a pointer, an argument, a result, va_arg, a member, an element, a union, a volatile object, a list of zeros */
#include <stdio.h>
#include <string.h>
#include <stdarg.h>
#include <stdlib.h>
struct S { int id; char name[60]; double d[6]; struct { long k; char z[17]; } in[3]; };
union U { char c[100]; long l[5]; struct S s; };
#pragma pack(push, 1)
struct P { char a; struct S s; union U u; };
#pragma pack(pop)
struct A { struct S rows[4]; int n; };
typedef struct S S;
static S mk(int i) { S s = { 0 }; s.id = i; snprintf(s.name, sizeof s.name, "n%d", i); s.d[5] = i * 0.5; s.in[2].z[16] = (char) ('a' + i); return s; }
static int sum(S s) { s.id += 1; return s.id + s.name[1] + (int) (s.d[5] * 2) + s.in[2].z[16]; }
static int sum2(S a, int k, S b) { return sum(a) * k - sum(b); }
static S pick(int c, S *a, const S *b) { return c ? *a : *b; }
static S copy_of(S s) { return s; }
static int va(int n, ...) { va_list ap; va_start(ap, n); int t = 0; while (n-- > 0) { S s = va_arg(ap, S); t = t * 3 + sum(s); } va_end(ap); return t; }
S gs = { 7, "global", { 1, 2, 3 } }, gz;
volatile S vs;
static S stat(void) { static S keep; keep.id++; return keep; }
int main(void) {
    S a = mk(3), b, c = { 0 }, *p = &a; S d = a;
    b = a; b.id = 4; c = b; *p = *p; d = *p;
    printf("%d %d %d %d %d\n", a.id, b.id, c.id, d.id, sum(b));
    S e = c.id > 3 ? a : b; S f = pick(0, &a, &b); f = pick(1, &a, &b); b = copy_of(mk(5)); a = b = mk(6);
    printf("%d %d %d %d %s %s\n", e.id, f.id, b.id, a.id, a.name, (a = b).name);
    printf("%d %d %d\n", sum2(a, 2, mk(1)), va(3, a, mk(2), gs), mk(9).id);
    struct P pk; memset(&pk, 1, sizeof pk); pk.s = a; pk.u.s = b; pk.u.s.id = 77; union U u = pk.u; pk.u = u; S g = pk.s;
    printf("%d %d %s %d\n", pk.a, u.s.id, g.name, pk.u.s.id);
    struct A arr = { { mk(1), mk(2) }, 2 }, arr2; arr2 = arr; arr2.rows[3] = arr.rows[1]; arr.rows[0] = arr2.rows[3];
    printf("%s %s %s %d\n", arr.rows[0].name, arr2.rows[0].name, arr2.rows[3].name, arr2.rows[2].id);
    vs = a; S h = vs; vs = vs; gz = gs; gs = h; stat(); h = stat();
    printf("%d %s %s %d\n", ((S) vs).id, gz.name, gs.name, h.id);
    S *hp = malloc(sizeof *hp * 3); hp[0] = (S) { .id = 11, .name = "lit" }; hp[2] = hp[0]; hp[1] = ({ S t = hp[2]; t.id++; t; });
    for (int i = 0; i < 2; i++) hp[i] = hp[i + 1];
    printf("%d %d %d %s\n", hp[0].id, hp[1].id, hp[2].id, hp[0].name); 
    int zeros[40] = { 0 }, some[9] = { 1, 2 }; char text[80] = "abc"; int z = 0; for (int i = 0; i < 40; i++) z += zeros[i]; for (int i = 0; i < 9; i++) z += some[i]; for (int i = 0; i < 80; i++) z += text[i];
    printf("%d\n", z); free(hp);
    S sw[2] = { a, b }; S t = sw[0]; sw[0] = sw[1]; sw[1] = t; (void) (a = b, 0); a = (z++, b);
    printf("%d %d %d\n", sw[0].id, sw[1].id, z);
    return 0;
}
