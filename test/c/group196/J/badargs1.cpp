// a call whose argument names what nothing declares: the name alone; a parenthesized initializer of such names alone is a function's parameters (1.6.214)
void g_1(int, int); void f_1(int n_1) {
 g_1(q1_1); }
void g_2(int, int); void f_2(int n_2) {
 g_2(q1_2, 2, 3); }
struct S_3 { void g_3(int, int); }; void f_3(S_3 s_3) {
 s_3.g_3(q1_3); }
struct S_4 { S_4(int, int); }; void f_4(int n_4) {
 S_4 s_4(q1_4); }
struct S_5 { S_5(int, int); }; void f_5(int n_5) {
 S_5(q1_5); }
template <class T_6> void g_6(T_6, T_6*); void f_6(int n_6) {
 g_6(q1_6); }
void g_7(int, int); void f_7(int n_7) {
 g_7(q1_7 + 2); }
void g_8(int, int); void f_8(int n_8) {
 g_8(h1_8(2)); }
void g_9(int, int); void f_9(int n_9) {
 g_9("a", q1_9); }
struct S_10 { S_10(int, int); }; void f_10(int n_10) {
 S_10 *p_10 = new S_10(q1_10); }
void f_11(int n_11) {
 int k_11(q1_11); }
void f_12(int n_12) {
 int k_12(q1_12, q2_12); }
struct S_13 { S_13(int, int); }; void f_13(int n_13) {
 S_13 s_13(q1_13, q2_13); }
struct S_14 { S_14(int, int); }; void f_14(int n_14) {
 S_14 s_14(q1_14, 2); }
struct S_15 { S_15(int, int); }; void f_15(int n_15) {
 S_15 s_15(2, q1_15); }
struct S_16 { S_16(int, int); }; void f_16(int n_16) {
 S_16 s_16(n_16, q1_16); }
struct S_17 { S_17(int, int); }; void f_17(int n_17) {
 S_17 s_17(q1_17 + 2, 2); }
struct S_18 { S_18(int, int); }; void f_18(int n_18) {
 S_18 s_18(q1_18(2), 2); }
struct S_19 { S_19(int, int); }; void f_19(int n_19) {
 S_19 s_19(q1_19.a_19, 2); }
struct S_20 { S_20(int, int); }; void f_20(int n_20) {
 S_20 s_20(q1_20[2], 2); }
struct S_21 { S_21(int, int); }; S_21 s_21(q1_21, 2);
struct S_22 { S_22(int, int); }; S_22 s_22(q1_22);
int k_23(q1_23);
int k_24(q1_24, 3);
struct S_25 { S_25(int); }; void f_25(int n_25) {
 S_25 s_25(q1_25); int m_25 = s_25; }
struct S_26 { S_26(int); }; void f_26(int n_26) {
 static S_26 s_26(q1_26); }
struct S_27 { S_27(int); }; void f_27(int n_27) {
 S_27 *s_27(q1_27); }
struct S_28 { S_28(int); }; static S_28 s_28(q1_28);
struct S_29 { S_29(int); int a_29; }; void f_29(int n_29) {
 S_29 s_29(q1_29); s_29.a_29 = 1; s_29(2); }
struct S_30 { S_30(int); int a_30; }; int f_30(int n_30) {
 S_30 s_30(q1_30); return s_30.a_30; }
struct S_31 { S_31(int, int); }; void f_31(int n_31) {
 S_31 s_31(q1_31, n_31); }
struct S_32 { S_32(int, int); }; void f_32(int n_32) {
 S_32 s_32(q1_32, q1_32); }
struct S_33 { S_33(int, int); }; void f_33(int n_33) {
 const S_33 s_33(q1_33), &r_33 = s_33; }
void f_34(int n_34) {
 auto k_34(q1_34); }
void f_35(int n_35) {
 double k_35(q1_35), j_35(2.0); }
void f_36(int n_36) {
 bool k_36(!q1_36); }
struct S_37 { S_37(int); }; void f_37(int n_37) { S_37
 s_37(q1_37); }
