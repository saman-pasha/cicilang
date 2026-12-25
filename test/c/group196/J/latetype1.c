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
int g_7(int n_7) { return (A_7)n_7 + zz; }
typedef int A_7;
struct B_8 { struct A_8 a_8; };
struct A_8 { int k_8; };
int g_8(struct B_8 *p_8) { return zz; }
A_9 *x_9;
struct A_9 { int k_9; };
typedef struct A_9 A_9;
int g_9(void) { return x_9->k_9 + zz; }
typedef A_10 *P_10;
typedef struct { int k_10; } A_10;
int g_10(P_10 x_10) { return x_10->k_10 + zz; }
typedef struct N_11 { int v_11; N_11 *next; } N_11;
int g_11(N_11 *p_11) { return p_11->next->v_11 + zz; }
typedef struct { int v_12; N_12 *next; } N_12;
int g_12(N_12 *p_12) { return p_12->next->v_12 + zz; }
struct N_13 { int v_13; N_13 *next; };
int g_13(struct N_13 *p_13) { return p_13->v_13 + zz; }
typedef enum E_14 { A_14, B_14 } E_14;
typedef struct N_14 { E_14 e_14; struct N_14 *n_14; } N_14;
int g_14(N_14 *p_14) { return p_14->n_14->e_14 + zz; }
typedef int (*F_15)(F_15);
int g_15(F_15 p_15) { return zz; }
int f_16(N_16 *p_16);
typedef struct N_16 { int v_16; } N_16;
int f_16(N_16 *p_16) { return p_16->v_16 + zz; }
int g_17(int n_17) { return A_17 + zz; }
typedef int A_17;
int g_18(int n_18) { A_18 = 3; return zz; }
typedef int A_18;
int g_19(int n_19) { return h_19(A_19) + zz; }
typedef int A_19;
int g_20(int n_20) { return A_20(n_20) + zz; }
typedef int A_20;
int g_21(int n_21) { return sizeof(A_21); }
typedef int A_21;
int g_22(int n_22) { A_22 * n_22; return zz; }
typedef int A_22;
int a_23 = A_23;
typedef int A_23;
int g_23(int n_23) { return zz; }
struct S_24 { Unk *n_24; int v_24; };
int g_24(struct S_24 *p_24) { return p_24->n_24->v_24 + zz; }
struct S_25 { Unk n_25; int v_25; };
int g_25(struct S_25 *p_25) { return p_25->n_25.v_25 + zz; }
typedef TA TB;
typedef TB TA;
TA u1; TB u2;
int gc(void) { return u1 + u2 + zz; }
