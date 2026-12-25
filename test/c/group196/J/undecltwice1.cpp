// a name that nothing declares used at several places (1.6.214)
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
int k_5 = zz;
int j_5[zz];
int j_6[zz];
int k_7 = 3;
int j_7[zz];
int l_7[zz];
void f_8() {
 int j_8[zz];
 int l_8[zz]; j_8[0] = l_8[zz]; }
template <int N_9> struct A_9 {};
A_9<zz> a_9;
A_9<zz> b_9;
int j_10[sizeof(zz)];
int l_10[sizeof(zz)];
typedef int T_11[zz];
typedef int U_11[zz];
T_11 a_11;
int f_12(int a_12[zz], int b_12);
int g_12(int a_12[zz]) { return a_12[0]; }
static_assert(zz == 3, "");
static_assert(zz, "");
enum { A_14 = zz };
enum { B_14 = zz + 1, C_14 };
int k_14 = C_14;
void f_15(int n_15) { switch (n_15) { case zz: ;
 case zz + 1: ; } }
alignas(zz) int a_16;
alignas(zz) int b_16;
struct S_17 { alignas(zz) int a_17;
 int b_17 : zz + 1; };
int k_18 = zz;
int j_18[zz];
int k_19 = zz;
int j_19[zy];
int k_20 = zz;
void f_20(int n_20) { int j_20[zz]; }
int k_21 = zz;
struct S_21 { int a_21[zz]; };
int k_22 = zz;
struct S_22 { int a_22 : zz; };
int k_23 = zz;
enum E_23 { A_23 = zz };
int k_24 = zz;
int m_24 = zz + 1;
int f_24(void) { return zz; }
int k_25 = zz;
int f_25(int a_25[zz]);
int k_26 = zz;
_Static_assert(zz, "");
int k_27 = zz;
typedef int T_27[zz];
int j_28[zz];
int k_28 = zz;
int j_29[zz];
int f_29(void) { return j_29[0] + zz; }
