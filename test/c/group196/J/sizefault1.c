// a bit-field, an array of no bound and an incomplete record under sizeof, _Alignof and typeof (1.6.214)
struct S_1 { int a_1; unsigned bf : 3; } s_1, *q_1; int f_1(void) { return sizeof(s_1.bf); }
struct S_2 { int a_2; unsigned bf : 3; } s_2, *q_2; int f_2(void) { int n_2 = sizeof s_2.bf; return n_2; }
struct S_3 { int a_3; unsigned bf : 3; } s_3, *q_3; int f_3(void) { return __alignof__(s_3.bf); }
struct S_4 { int a_4; unsigned bf : 3; } s_4, *q_4; int k_4 = sizeof(s_4.bf);
struct S_5 { int a_5; unsigned bf : 3; } s_5, *q_5; int f_5(void) { return sizeof(q_5->bf) + sizeof((q_5->bf)); }
struct S_6 { int a_6; unsigned bf : 3; } s_6, *q_6; int f_6(void) { return sizeof(+q_6->bf) + sizeof(q_6->bf = 1) + sizeof(q_6->bf + 1) + sizeof((0, q_6->bf)) + sizeof(1 ? q_6->bf : q_6->bf); }
struct S_7 { int a_7; unsigned bf : 3; } s_7, *q_7; int f_7(void) { return sizeof(q_7->bf++) + sizeof(++q_7->bf); }
struct S_8 { int a_8; unsigned bf : 3; } s_8, *q_8; int f_8(void) { __typeof__(s_8.bf) x_8 = 1; return x_8; }
struct S_9 { int a_9; unsigned bf : 3; } s_9, *q_9; int f_9(void) { return __alignof__(s_9.bf); }
struct S_10 { int a_10; unsigned bf : 3; } s_10, *q_10; int g_10(void); int f_10(void) { return sizeof(g_10) + sizeof(void) + sizeof(*(void *)0); }
struct S_11 { int a_11; unsigned bf : 3; } s_11, *q_11; enum { A_11 = sizeof(s_11.bf) }; char c_11[sizeof(s_11.bf)];
int f_12(void) { return sizeof(int[]); }
int f_13(void) { return _Alignof(int[]); }
int k_14 = sizeof(int[]);
extern int a_15[]; int f_15(void) { return sizeof(a_15) + sizeof a_15; }
extern int a_16[]; int f_16(void) { return _Alignof(a_16); }
int f_17(void) { return sizeof(int(void)) + sizeof(void) + _Alignof(void) + _Alignof(int(void)); }
struct I_18; int f_18(void) { return sizeof(struct I_18) + _Alignof(struct I_18); }
struct I_19; int k_19 = sizeof(struct I_19);
struct I_20; extern struct I_20 i_20; int f_20(void) { return sizeof(i_20); }
struct I_21; struct I_21 *p_21; int f_21(void) { return sizeof(*p_21) + sizeof(p_21[0]); }
struct S_22 { int a_22; char c_22[sizeof(struct S_22)]; };
int f_23(void) { _Static_assert(sizeof(int[]) == 1, ""); return 0; }
int f_24(int n_24) { switch (n_24) { case sizeof(int[]): ; } return 0; }
enum E_25; int f_25(int n_25) { return sizeof(enum E_25); }
struct I_26; struct I_26 *g_26(void); int f_26(int n_26) { return sizeof(*g_26()) + sizeof g_26()[0]; }
union U_27; typedef union U_27 V_27; V_27 *v_27; int f_27(int n_27) { V_27 *w_27 = v_27; return w_27 == v_27 ? sizeof(V_27) : 1; }
struct Iq; enum { Aq = sizeof(struct Iq) };
char cq[sizeof(struct Iq)];
typedef struct Iq Jq; enum { Bq = sizeof(Jq) };
int fq(int n) { switch (n) { case sizeof(struct Iq): ; }
 return _Alignof(Jq); }
