// a declarator's name or bound before an operator (1.6.214)
void f_1(int n_1) {
 int a_1-b_1;
 n_1 = zz; }
void f_2(int n_2) {
 int c_2.b_2;
 n_2 = zz; }
void f_3(int n_3) {
 int h_3*;
 n_3 = zz; }
void f_4(int n_4) {
 int h_4&;
 n_4 = zz; }
void f_5(int n_5) {
 int h_5<3;
 n_5 = zz; }
void f_6(int n_6) {
 int h_6>3;
 n_6 = zz; }
void f_7(int n_7) {
 int h_7 += 3;
 n_7 = h_7 + zz; }
void f_8(int n_8) {
 int h_8++;
 n_8 = h_8 + zz; }
void f_9(int n_9) {
 int h_9->a_9 = 3;
 n_9 = h_9 + zz; }
void f_10(int n_10) {
 int h_10!;
 n_10 = h_10 + zz; }
void f_11(int n_11) {
 int h_11[2]-1;
 n_11 = h_11[0] + zz; }
void f_12(int n_12) {
 int *h_12-1, k_12;
 n_12 = k_12 + zz; }
typedef struct { int m_13; } T_13;
void f_13(int n_13) {
 T_13 h_13.m_13 = 3;
 n_13 = zz; }
struct S_14 { int m_14; };
void f_14(int n_14) {
 struct S_14 h_14.m_14 = 3;
 n_14 = zz; }
struct S_15 {
 int a_15-b_15;
 int c_15; };
int k_15 = zz;
struct S_16 {
 int a_16.b_16;
 int c_16; };
int k_16 = zz;
struct S_17 {
 int a_17*;
 int c_17; };
int k_17 = zz;
struct S_18 {
 int a_18 += 3;
 int c_18; };
int k_18 = zz;
int a_19*;
int k_19 = zz;
int a_20&;
int k_20 = zz;
int a_21+;
int k_21 = zz;
int a_22?;
int k_22 = zz;
int a_23<3;
int k_23 = zz;
int a_24>;
int k_24 = zz;
void f_25(int n_25) {
 n_25 = 2; int a_25? 1 : 2;
 n_25 = zz; }
void f_26(int n_26) {
 const char *s_26 % 3;
 n_26 = zz; }
int a_27 += 3;
int k_27 = zz;
int a_28 == 3;
int k_28 = zz;
int a_29[2] + 3;
int k_29 = zz;
void f_30(int n_30) {
 int a_30 = 1, b_30-2;
 n_30 = zz; }
void f_31(int n_31) {
 int a_31 == 1, b_31 != 2;
 n_31 = zz; }
