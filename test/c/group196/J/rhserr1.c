// an assignment and a return whose value has an error in C (1.6.214)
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
 return zz; }
void f_6(int n_6) {
 return n_6 + zz; }
void f_7(int n_7) {
 int a_7[3];
 return a_7 = zz; }
int f_8(int n_8) {
 return; }
struct S_9 { int a_9; }; int f_9(struct S_9 s_9) {
 return s_9.q_9; }
struct S_10 { int a_10; }; void f_10(struct S_10 s_10) {
 return s_10.q_10; }
int *f_11(double d_11) {
 return d_11 + zz; }
