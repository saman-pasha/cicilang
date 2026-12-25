// a default member initializer at fault with no object of its class (1.6.214)
struct S_1 { int b_1 = 2.5; };
S_1 s_1;
struct S_2 { int b_2{"a"}; };
S_2 s_2;
struct S_3 { int b_3{1, 2}; };
S_3 s_3;
struct S_4 { int b_4 = zz; };
S_4 s_4;
struct S_5 { int *b_5 = 3; };
S_5 s_5;
struct S_6 { int &b_6 = 3; };
S_6 s_6;
enum E_7 { A_7 }; struct S_7 { E_7 b_7{3}; };
struct S_8 {
 int *c_8 = 3;
 };
struct S_9 { int d_9 = 2.5; int *c_9 = 3; };
struct S_10 { int *c_10 = 3; int d_10 = 2; };
struct S_11 { int *c_11 = 3; int *d_11 = 2; };
struct S_12 { int *c_12 = 3; int d_12; };
struct S_13 { int *c_13 = 3; void f_13() {} };
struct S_14 {
 int d_14 = 2.5;
 int *c_14 = 3;
 int e_14 = 3.5;
 };
struct S_15 {
 int d_15 = 2.5;
 int *c_15 = 3;
 S_15() = default; };
struct S_16 { int *c_16 = 3; };
struct S_17 { int c_17 = "a"; };
struct Q_18 { int k_18; }; struct S_18 { int c_18 = Q_18(); };
struct Q_19 { Q_19(int); }; struct S_19 { Q_19 c_19; };
struct Q_20 { Q_20(int); }; struct S_20 { Q_20 c_20 = "a"; };
struct Q_21 { Q_21(int); }; struct S_21 { Q_21 c_21{}; };
struct S_22 { int &c_22 = 3; };
struct S_23 { int c_23 = m_23; int m_23; };
struct S_24 { int c_24 = this; };
struct S_25 { char *c_25 = "a"; };
struct S_26 { int c_26[2] = 3; };
struct S_27 { int c_27 = {1, 2}; };
struct S_28 { void (*c_28)(int) = 3; };
enum E_29 { A_29 }; struct S_29 { E_29 c_29 = 3; };
struct S_30 { bool c_30 = "a"; double *d_30 = 2.5; };
struct S_31 { int c_31 = nullptr; };
struct S_32 { S_32 *c_32 = this; int *d_32 = this; };
