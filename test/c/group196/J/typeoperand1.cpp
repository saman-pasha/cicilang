// a type's word where an operand is wanted (1.6.214)
int g_1(int); void f_1(int n_1) {
 return int;
 n_1 = zz; }
int g_2(int); void f_2(int n_2) {
 g_2(int);
 n_2 = zz; }
int g_3(int); void f_3(int n_3) {
 n_3 = 2 + int;
 n_3 = zz; }
int g_4(int); void f_4(int n_4) {
 g_4(2, int);
 n_4 = zz; }
int g_5(int); void f_5(int n_5) {
 n_5 = int + 2;
 n_5 = zz; }
int g_6(int); void f_6(int n_6) {
 n_6 = (int);
 n_6 = zz; }
int g_7(int); void f_7(int n_7) {
 n_7 = struct S_7;
 n_7 = zz; }
int g_8(int); void f_8(int n_8) {
 int k_8 = double;
 n_8 = zz; }
int g_9(int); void f_9(int n_9) {
 int k_9[] = { int };
 n_9 = zz; }
int k_10 = int;
int j_10 = zz;
int g_11(int); void f_11(int n_11) {
 n_11 = unsigned int;
 n_11 = zz; }
int g_12(int); void f_12(int n_12) {
 n_12 = g_12(int x_12);
 n_12 = zz; }
int g_13(int); void f_13(int n_13) {
 g_13(int n_13);
 n_13 = zz; }
int g_14(int); void f_14(int n_14) {
 n_14[int] = 2;
 n_14 = zz; }
int g_15(int); void f_15(int n_15) {
 n_15 ? int : 2;
 n_15 = zz; }
int g_16(int); void f_16(int n_16) {
 -int;
 n_16 = zz; }
int g_17(int); void f_17(int n_17) {
 *int;
 n_17 = zz; }
int g_18(int); void f_18(int n_18) {
 n_18 = const;
 n_18 = zz; }
int g_19(int); void f_19(int n_19) {
 n_19 = return;
 n_19 = zz; }
int g_20(int); void f_20(int n_20) {
 n_20 = if;
 n_20 = zz; }
int g_21(int); void f_21(int n_21) {
 int k_21[] = { 1, int, 3 };
 n_21 = zz; }
int g_22(int); void f_22(int n_22) {
 g_22(n_22, int x_22, 3);
 int m_22 = g_22(double d_22);
 n_22 = zz; }
int g_23(int); void f_23(int n_23) {
 n_23 = n_23 * int;
 n_23 = n_23 & int;
 n_23 = n_23 && int;
 n_23 = zz; }
int g_24(int); void f_24(int n_24) {
 n_24 += int;
 n_24 = g_24(g_24(int));
 n_24 = zz; }
int g_25(int); void f_25(int n_25) {
 if (n_25 == int) n_25 = 2;
 while (g_25(int)) n_25 = 2;
 n_25 = zz; }
int g_26(int);
int main(void) {
 int k_26 = 3;
 g_26(int k_26);
 return 0; }
