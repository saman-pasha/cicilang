/* the copies that the lowering writes for a record, each form in a function of its own: held to clang's own llvm.memcpy and llvm.memset,
   their alignments, their sizes and their volatile mark (out/P/moves.sh, three targets) */
typedef __builtin_va_list va_list;
struct S { int id; char name[60]; double d[6]; };
struct C { char c[33]; };
struct I { int a[5]; };
union U { char c[50]; long l; };
struct __attribute__((packed)) P { char a; struct S s; union U u; struct I i[2]; };
struct __attribute__((packed, aligned(2))) Q { struct S s; char z; };
struct A { _Alignas(32) struct S s; };
typedef struct S S1 __attribute__((aligned(1)));
typedef struct S S4 __attribute__((aligned(4)));
struct In { long v[4]; };
struct __attribute__((packed)) Lw { struct In in; };
struct Small { long a, b; };
struct S gs, *gp; volatile struct S vs; struct C gc; struct I gi[4]; union U gu; struct P pk; struct Q pq; struct A ga; struct In gin;
void use(void *);
void assign(void) { gs = *gp; }
void through(struct S *p, struct S *q) { *p = *q; }
void chars(struct C *p) { gc = *p; }
void ints(int i) { gi[i] = gi[i + 1]; }
void unions(union U *p) { *p = gu; }
void pack_in(struct S *p) { pk.s = *p; }
void pack_out(struct S *p) { *p = pk.s; }
void pack_union(void) { pk.u = gu; }
void pack_elem(int i, struct I *p) { pk.i[i] = *p; }
void pack_two(struct S *p) { pq.s = *p; }
void pack_at(struct P *p) { *p = pk; }
void low1(S1 *p) { gs = *p; }
void low1_to(S1 *p) { *p = gs; }
void low4(S4 *p, S4 *q) { *p = *q; }
void high(struct A *p) { ga = *p; }
void packed_one(struct Lw *p) { gin = p->in; }
void vol_from(struct S *p) { *p = vs; }
void vol_to(struct S *p) { vs = *p; }
void vol_both(volatile struct S *p) { vs = *p; }
void vol_read(void) { vs; }
void init(struct S *p) { struct S a = *p; use(&a); }
void member(struct A *p) { gs = p->s; }
struct S result(struct S *p) { return *p; }
struct I ints_result(struct I *p) { return *p; }
void value(void) { struct S a, b; a = b = gs; use(&a); use(&b); }
void comma(int i) { gs = (use(&i), *gp); }
void block(void) { gs = ({ struct S t = *gp; t.id++; t; }); }
void thrown(void) { *gp; (void) *gp, use(0); }
void loop(int n) { for (gs = *gp; n; gs = *gp) n--; }
void small(struct Small *p, struct Small *q) { *p = *q; }
void zero(void) { struct S a = { 0 }; use(&a); }
void zeros(void) { long a[40] = { 0 }; use(a); }
void zero_union(void) { union U a = { .l = 0 }; use(&a); }
void zero_packed(void) { struct P a = { 0 }; use(&a); }
/* two arms, one copy: of the lower alignment and volatile where one is. own: cond_low copy 8 1 112 false; own: cond_vol copy 8 8 112 true */
void cond_low(int c, S1 *p) { gs = c ? *p : *gp; }
void cond_vol(int c) { gs = c ? *gp : vs; }
