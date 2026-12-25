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
 if (int) n_5 = 2;
 n_5 = zz; }
int g_6(int); void f_6(int n_6) {
 n_6 = int + 2;
 n_6 = zz; }
int g_7(int); void f_7(int n_7) {
 n_7 = (int);
 n_7 = zz; }
int g_8(int); void f_8(int n_8) {
 n_8 = struct S_8;
 n_8 = zz; }
int g_9(int); void f_9(int n_9) {
 int k_9 = double;
 n_9 = zz; }
int g_10(int); void f_10(int n_10) {
 int k_10[] = { int };
 n_10 = zz; }
int k_11 = int;
int j_11 = zz;
int g_12(int); void f_12(int n_12) {
 n_12 = unsigned int;
 n_12 = zz; }
int g_13(int); void f_13(int n_13) {
 n_13 = g_13(int x_13);
 n_13 = zz; }
int g_14(int); void f_14(int n_14) {
 g_14(int n_14);
 n_14 = zz; }
int g_15(int); void f_15(int n_15) {
 -int;
 n_15 = zz; }
int g_16(int); void f_16(int n_16) {
 *int;
 n_16 = zz; }
int g_17(int); void f_17(int n_17) {
 n_17 = const;
 n_17 = zz; }
int g_18(int); void f_18(int n_18) {
 n_18 = return;
 n_18 = zz; }
int g_19(int); void f_19(int n_19) {
 n_19 = if;
 n_19 = zz; }
int g_20(int); void f_20(int n_20) {
 int k_20[] = { 1, int, 3 };
 n_20 = zz; }
int g_21(int); void f_21(int n_21) {
 g_21(n_21, int x_21, 3);
 int m_21 = g_21(double d_21);
 n_21 = zz; }
int g_22(int); void f_22(int n_22) {
 n_22 = n_22 * int;
 n_22 = n_22 & int;
 n_22 = n_22 && int;
 n_22 = zz; }
int g_23(int); void f_23(int n_23) {
 n_23 += int;
 n_23 = g_23(g_23(int));
 n_23 = zz; }
int g_24(int); void f_24(int n_24) {
 if (n_24 == int) n_24 = 2;
 while (g_24(int)) n_24 = 2;
 n_24 = zz; }
int g_25(int);
int main(void) {
 int k_25 = 3;
 g_25(int k_25);
 return 0; }
