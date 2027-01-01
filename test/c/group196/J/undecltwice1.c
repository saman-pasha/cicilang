// a name that nothing declares used at several places in C (1.6.214)
struct S_1 { int b_1[zz]; int c_1; };
struct T_1 { int b_1[zz]; int c_1; };
int g_1(T_1 *p_1) {
 return p_1->b_1[0] + p_1->d_1; }
struct S_2 { int b_2 : zz; int c_2; };
struct T_2 { int b_2 : zz; int c_2; };
int g_2(T_2 *p_2) {
 return p_2->b_2 + p_2->d_2; }
struct S_3 { int b_3 : zz; int c_3; };
struct T_3 { int b_3[zz]; int c_3; };
int g_3(T_3 *p_3) {
 return p_3->b_3[0] + p_3->d_3; }
struct S_4 { Unk b_4; int c_4; };
struct T_4 { Unk b_4; int c_4; };
int g_4(T_4 *p_4) {
 return p_4->b_4 + p_4->d_4; }
int j_5[zz];
int k_6 = 3;
int j_6[zz];
int l_6[zz];
void f_7() {
 int j_7[zz];
 int l_7[zz]; j_7[0] = l_7[zz]; }
int j_8[sizeof(zz)];
int l_8[sizeof(zz)];
typedef int T_9[zz];
typedef int U_9[zz];
T_9 a_9;
int f_10(int a_10[zz], int b_10);
int g_10(int a_10[zz]) { return a_10[0]; }
_Static_assert(zz == 3, "");
_Static_assert(zz, "");
enum { A_12 = zz };
enum { B_12 = zz + 1, C_12 };
int k_12 = C_12;
void f_13(int n_13) { switch (n_13) { case zz: ;
 case zz + 1: ; } }
_Alignas(zz) int a_14;
_Alignas(zz) int b_14;
struct S_15 { _Alignas(zz) int a_15;
 int b_15 : zz + 1; };
int k_16 = zz;
int j_16[zz];
int k_17 = zz;
int j_17[zy];
int k_18 = zz;
void f_18(int n_18) { int j_18[zz]; }
int k_19 = zz;
struct S_19 { int a_19[zz]; };
int k_20 = zz;
struct S_20 { int a_20 : zz; };
int k_21 = zz;
enum E_21 { A_21 = zz };
int k_22 = zz;
int m_22 = zz + 1;
int f_22(void) { return zz; }
int k_23 = zz;
int f_23(int a_23[zz]);
int k_24 = zz;
_Static_assert(zz, "");
int k_25 = zz;
typedef int T_25[zz];
int j_26[zz];
int k_26 = zz;
int j_27[zz];
int f_27(void) { return j_27[0] + zz; }
