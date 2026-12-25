// an assignment and a return whose value has an error: its own word alone (1.6.214)
void f_1(int n_1) {
 int a_1[3];
 a_1 = zz; }
void f_2(int n_2) {
 int a_2[n_2];
 a_2 = zz; }
void f_3(int n_3) {
 int a_3[3], *p_3;
 a_3 += zz; a_3++; 5 = zz; n_3 + 1 = zz; f_3 = zz; &n_3 = zz; *p_3 = zz; p_3->a_3 = zz; }
void f_4(int n_4) {
 const int a_4 = 3;
 a_4 = zz; }
void f_5(int n_5) {
 const int a_5 = 3;
 a_5 = zz.x_5; a_5 = zz(1); a_5 = n_5 + zz; a_5 = -zz; a_5 = (zz); a_5 = n_5 ? zz : 1;  a_5 = zz[0]; a_5 = sizeof(zz); }
struct S_6 { int m_6; }; void f_6(const S_6 s_6) {
 s_6.m_6 = zz; s_6.m_6 += zz;
 s_6.q_6 = zz;
 s_6.m_6 = s_6.q_6;
 yy = zz; }
void f_7(int n_7) {
 const int a_7 = 3;
 int k_7 = (a_7 = zz);
 k_7 = (a_7 = zz) + 1;
 if (a_7 = zz) n_7 = 1;
 return a_7 = zz; }
struct S_8 { const int m_8; void f_8() { m_8 = zz; m_8 = 1; } void g_8() const { m_8 = zz; k_8 = zz; k_8 = 3; } int k_8; };
struct S_9 { int m_9; }; void f_9(S_9 *s_9) {
 int a_9[3];
 a_9 = s_9->q_9;
 a_9 = *s_9; a_9 = s_9; a_9 = "a";
 s_9 = zz;
 *s_9 = zz;
 s_9->m_9 = zz; s_9->m_9 = s_9->k_9; }
enum E_10 { A_10, B_10 }; void f_10() {
 A_10 = zz;
 A_10 = 1;
 f_10 = zz;
 nullptr = zz;
 "a" = zz; }
void f_11(int n_11, int *p_11) {
 p_11 += zz; p_11 -= zz; n_11 %= zz; p_11 *= zz;
 p_11 *= 2.5; n_11 <<= zz + 1;
 ++zz; zz++; -zz; !zz; ~zz; *zz; &zz; zz->a_11; zz.b_11; zz[3]; zz(3); }
void f_12(int n_12, int *p_12) {
 n_12 = (zz, 3); n_12 = (3, zz); p_12 = n_12 + zz; p_12 = zz + n_12; p_12 = zz ? 1 : 2; p_12 = n_12 ? 1 : zz;
 n_12 = zz ? p_12 : p_12; }
void f_13(int n_13) {
 return zz; }
void f_14(int n_14) {
 return n_14 + zz; }
void f_15(int n_15) {
 int a_15[3];
 return a_15 = zz; }
int f_16(int n_16) {
 return; }
struct S_17 { int a_17; }; int f_17(struct S_17 s_17) {
 return s_17.q_17; }
struct S_18 { int a_18; }; void f_18(struct S_18 s_18) {
 return s_18.q_18; }
int *f_19(double d_19) {
 return d_19 + zz; }
void f_20(int n_20) {
 if (n_20) return zz(3);
 return zz.a_20; }
template <class T_21> void f_21(T_21 n_21) {
 const int a_21 = 3;
 a_21 = zz;
 n_21 = zz;
 5 = zz; }
void f_22(int n_22) {
 typedef int T_22[zz];
 zz; }
void f_23(int n_23) {
 typedef char T_23[n_23][3];
 auto l_23 = [] { T_23 a_23; a_23[0][0] = 1; };
 l_23(); zz; }
