// a bit-field, void, a function type and an array of no bound under sizeof and alignof (1.6.214)
struct S_1 { int a_1; unsigned bf : 3; } s_1, *q_1; int f_1(void) { return sizeof(s_1.bf); }
struct S_2 { int a_2; unsigned bf : 3; } s_2, *q_2; int f_2(void) { int n_2 = sizeof s_2.bf; return n_2; }
struct S_3 { int a_3; unsigned bf : 3; } s_3, *q_3; int f_3(void) { return _Alignof(s_3.bf); }
struct S_4 { int a_4; unsigned bf : 3; } s_4, *q_4; int k_4 = sizeof(s_4.bf);
struct S_5 { int a_5; unsigned bf : 3; } s_5, *q_5; int f_5(void) { return sizeof(q_5->bf) + sizeof((q_5->bf)); }
struct S_6 { int a_6; unsigned bf : 3; } s_6, *q_6; int f_6(void) { return sizeof(+q_6->bf) + sizeof(q_6->bf = 1) + sizeof(q_6->bf + 1) + sizeof((0, q_6->bf)) + sizeof(1 ? q_6->bf : q_6->bf); }
struct S_7 { int a_7; unsigned bf : 3; } s_7, *q_7; int f_7(void) { return sizeof(q_7->bf++) + sizeof(++q_7->bf); }
struct S_8 { int a_8; unsigned bf : 3; } s_8, *q_8; int f_8(void) { __typeof__(s_8.bf) x_8 = 1; return x_8; }
struct S_9 { int a_9; unsigned bf : 3; } s_9, *q_9; int f_9(void) { return __alignof__(s_9.bf); }
struct S_10 { int a_10; unsigned bf : 3; } s_10, *q_10; enum { A_10 = sizeof(s_10.bf) }; char c_10[sizeof(s_10.bf)];
int f_11() { return sizeof(void); }
int f_12() { return alignof(void); }
int k_13 = sizeof(void);
int f_14() { return sizeof(*(void *)0); }
struct I_15; int f_15() { return sizeof(I_15); }
struct I_16; int f_16() { return alignof(I_16); }
struct I_17; int k_17 = sizeof(I_17);
struct I_18; extern I_18 i_18; int f_18() { return sizeof(i_18) + sizeof i_18; }
int g_19(); int f_19() { return sizeof(g_19); }
int g_20(); int f_20() { return sizeof(int()); }
int g_21(); int f_21() { return alignof(int()); }
int f_22() { return sizeof(int[]); }
extern int a_23[]; int f_23() { return sizeof(a_23); }
int f_24() { return alignof(int[]); }
int f_25(void *p_25) { return sizeof *p_25; }
int f_26() { char c_26[sizeof(void)]; return 0; }
enum { A_27 = sizeof(void) };
typedef void V_28; int f_28() { return sizeof(V_28) + sizeof(const void); }
void g_29(); int f_29() { return sizeof(g_29()); }
template <class T_30> int f_30() { return sizeof(T_30); } int k_30() { return f_30<void>(); }
template <class T_31> int f_31(T_31 *p_31) { return sizeof(void) + sizeof(T_31); } int k_31() { return f_31((int *)0); }
struct S_32 { int m_32() { return sizeof(void); } };
int f_33() { static_assert(sizeof(void) == 1); return 0; }
struct S_34 { int m_34() { return sizeof(S_34); } char c_34[sizeof(S_34)]; };
struct S_35 { int m_35() { char d_35[sizeof(S_35)]; return sizeof(S_35); } char c_35[4]; int k_35 = sizeof(S_35); };
class S_36 { char c_36[alignof(S_36)]; };
struct T_37 { int a_37; }; struct S_37 { char c_37[sizeof(T_37)]; struct T_37 { int a_37[4]; }; };
struct S_38 { static const int n_38 = 3; char c_38[n_38]; S_38 *p_38[sizeof(S_38 *)]; };
