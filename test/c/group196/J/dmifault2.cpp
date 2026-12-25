// a braced default member initializer that narrows (1.6.214)
struct S_1 {
 int k_1;
 long b_1{3.0};
 S_1() : k_1(1) {}
 };
struct S_2 {
 int f_2{4.0};
 long l_2{3.0};
 };
S_2 s_2;
struct S_3 {
 unsigned u_3{-1};
 long c_3{2.0};
 S_3(int) {}
 S_3() {} };
void f_3() { S_3 s_3, t_3(1); }
struct S_4 { int k_4; long l_4{3.0}; };
void f_4() { S_4 s_4{}, t_4 = {1}, u_4{1, 2}; }
