// a type's name that is used before its declaration
typedef A_1 B_1;
typedef int A_1;
B_1 x_1;
int g_1(void) { return x_1 + zz; }
A_2 x_2;
typedef int A_2;
int g_2(void) { return x_2 + zz; }
int g_3(A_3 x_3) { return zz; }
typedef int A_3;
struct S_4 { A_4 a_4; };
typedef int A_4;
int g_4(struct S_4 *p_4) { return p_4->a_4 + zz; }
int g_5(void) { A_5 a_5; return zz; }
typedef int A_5;
int g_6(int n_6) { return sizeof(A_6) + zz; }
typedef int A_6;
A_7 *x_7;
struct A_7 { int k_7; };
typedef struct A_7 A_7;
int g_7(void) { return x_7->k_7 + zz; }
typedef A_8 *P_8;
typedef struct { int k_8; } A_8;
int g_8(P_8 x_8) { return x_8->k_8 + zz; }
typedef struct N_9 { int v_9; N_9 *next; } N_9;
int g_9(N_9 *p_9) { return p_9->next->v_9 + zz; }
typedef struct { int v_10; N_10 *next; } N_10;
int g_10(N_10 *p_10) { return p_10->next->v_10 + zz; }
struct N_11 { int v_11; N_11 *next; };
int g_11(struct N_11 *p_11) { return p_11->v_11 + zz; }
typedef enum E_12 { A_12, B_12 } E_12;
typedef struct N_12 { E_12 e_12; struct N_12 *n_12; } N_12;
int g_12(N_12 *p_12) { return p_12->n_12->e_12 + zz; }
typedef int (*F_13)(F_13);
int g_13(F_13 p_13) { return zz; }
int f_14(N_14 *p_14);
typedef struct N_14 { int v_14; } N_14;
int f_14(N_14 *p_14) { return p_14->v_14 + zz; }
int g_15(int n_15) { return A_15 + zz; }
typedef int A_15;
int g_16(int n_16) { A_16 = 3; return zz; }
typedef int A_16;
int g_17(int n_17) { return h_17(A_17) + zz; }
typedef int A_17;
int g_18(int n_18) { return A_18(n_18) + zz; }
typedef int A_18;
int g_19(int n_19) { return sizeof(A_19); }
typedef int A_19;
int g_20(int n_20) { A_20 * n_20; return zz; }
typedef int A_20;
int a_21 = A_21;
typedef int A_21;
int g_21(int n_21) { return zz; }
struct S_22 { Unk *n_22; int v_22; };
int g_22(struct S_22 *p_22) { return p_22->n_22->v_22 + zz; }
struct S_23 { Unk n_23; int v_23; };
int g_23(struct S_23 *p_23) { return p_23->n_23.v_23 + zz; }
struct S_24 { struct S2_24 n_24; int v_24; };
int g_24(struct S_24 *p_24) { return p_24->n_24.v_24 + zz; }
typedef TA TB;
typedef TB TA;
TA u1; TB u2;
int gc(void) { return u1 + u2 + zz; }
namespace a { int ga(Tx n) { return zz; } }
typedef int Tx;
namespace a { Tx tx; int gb() { return tx + zz; } }
struct Sx { void f() { Ty a; a = zz; } typedef int Ty; };
namespace a { int gd(Tw n) { return zz; } }
namespace b { typedef int Tw; }
struct Sy { int f() { Tz a = 1; return a + zz; } int g() { Sz s; Ez e; return zz; } typedef int Tz; struct Sz { int k; }; enum Ez { E1z }; };
typedef long Tz;
struct Sz { int j; };
enum Ez { E2z };
