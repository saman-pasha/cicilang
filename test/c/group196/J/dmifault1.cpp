// a default member initializer at fault with no object of its class (1.6.214)
struct S_1 { int b_1{2.5}; };
struct S_2 { int b_2{2.5}; };
void f_2() { S_2 s_2;
 S_2 t_2; }
struct S_3 { int b_3 = 2.5; };
S_3 s_3;
struct S_4 { int b_4{"a"}; };
S_4 s_4;
struct S_5 { int b_5{1, 2}; };
S_5 s_5;
struct S_6 { int b_6 = zz; };
S_6 s_6;
struct S_7 { int *b_7 = 3; };
S_7 s_7;
struct S_8 { int &b_8 = 3; };
S_8 s_8;
enum E_9 { A_9 }; struct S_9 { E_9 b_9{3}; };
struct S_10 {
 int *c_10 = 3;
 };
struct S_11 { int d_11 = 2.5; int *c_11 = 3; };
struct S_12 { int *c_12 = 3; int d_12 = 2; };
struct S_13 { int *c_13 = 3; int *d_13 = 2; };
struct S_14 { int *c_14 = 3; int d_14; };
struct S_15 { int *c_15 = 3; void f_15() {} };
struct S_16 {
 int d_16 = 2.5;
 int *c_16 = 3;
 int e_16 = 3.5;
 };
struct S_17 {
 int d_17 = 2.5;
 int *c_17 = 3;
 S_17() = default; };
struct S_18 { int *c_18 = 3; };
struct S_19 { int c_19 = "a"; };
struct Q_20 { int k_20; }; struct S_20 { int c_20 = Q_20(); };
struct Q_21 { Q_21(int); }; struct S_21 { Q_21 c_21; };
struct Q_22 { Q_22(int); }; struct S_22 { Q_22 c_22 = "a"; };
struct Q_23 { Q_23(int); }; struct S_23 { Q_23 c_23{}; };
struct S_24 { int &c_24 = 3; };
struct S_25 { int c_25 = m_25; int m_25; };
struct S_26 { int c_26 = this; };
struct S_27 { char *c_27 = "a"; };
struct S_28 { int c_28[2] = 3; };
struct S_29 { int c_29 = {1, 2}; };
struct S_30 { void (*c_30)(int) = 3; };
enum E_31 { A_31 }; struct S_31 { E_31 c_31 = 3; };
struct S_32 { bool c_32 = "a"; double *d_32 = 2.5; };
struct S_33 { int c_33 = nullptr; };
struct S_34 { S_34 *c_34 = this; int *d_34 = this; };
