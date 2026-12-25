// a class before the line that completes it
struct B_1 { struct A_1 a_1; };
struct A_1 { int k_1; };
struct A_2;
struct B_2 { A_2 a_2; };
struct A_2 { int k_2; };
struct A_3;
struct B_3 { A_3 a_3[2]; };
struct A_3 { int k_3; };
struct A_4;
struct B_4 : A_4 { };
struct A_4 { int k_4; };
struct A_5;
A_5 x_5;
struct A_5 { int k_5; };
struct A_6;
extern A_6 x_6;
struct A_6 { int k_6; };
struct A_7;
static A_7 x_7;
struct A_7 { int k_7; };
struct A_8;
int n_8 = sizeof(A_8);
struct A_8 { int k_8; };
struct A_9;
int f_9(A_9 a_9) { return 0; }
struct A_9 { int k_9; };
struct A_10;
A_10 f_10(int);
struct A_10 { int k_10; };
struct A_11;
A_11 f_11(int) { throw 1; }
struct A_11 { int k_11; };
struct A_12;
int f_12(A_12 *p_12) { return p_12->k_12; }
struct A_12 { int k_12; };
struct A_13;
int f_13(A_13 &p_13) { return p_13.k_13; }
struct A_13 { int k_13; };
struct A_14;
int f_14() { A_14 a_14; return 0; }
struct A_14 { int k_14; };
struct A_15;
void *f_15() { return new A_15; }
struct A_15 { int k_15; };
struct A_16;
void f_16(A_16 *p_16) { p_16++; }
struct A_16 { int k_16; };
struct A_17;
int f_17(A_17 *p_17) { return sizeof *p_17; }
struct A_17 { int k_17; };
struct A_18;
struct B_18 { static A_18 a_18; A_18 f_18(A_18); A_18 *p_18; };
struct A_18 { int k_18; };
struct A_19;
struct B_19 { int f_19(A_19 *p_19) { return p_19->k_19; } };
struct A_19 { int k_19; };
class A_20;
class B_20 { A_20 a_20; };
class A_20 { public: int k_20; };
struct A_21;
int f_21(A_21 *p_21, A_21 *q_21) { return p_21 - q_21; }
struct A_21 { int k_21; };
struct A_22;
int f_22(A_22 *p_22) { return p_22[1].k_22; }
struct A_22 { int k_22; };
struct B_23 { B_23 b_23; };
struct A_24;
struct B_24 { A_24 a_24; };
struct A_24 { B_24 b_24; };
struct A_25;
int n_25 = sizeof(A_25);
struct A_25 { int k_25; };
struct A_26;
int f_26() { return sizeof(A_26); }
struct A_26 { int k_26; };
struct A_27;
int a_27[sizeof(A_27)];
struct A_27 { int k_27; };
struct A_28;
void *f_28() { return new A_28; }
struct A_28 { int k_28; };
struct A_29;
struct A_29 *g_29(struct A_29 *);
struct A_29 { int k_29; };
struct A_29 *g_29(struct A_29 *p_29) { p_29->k_29 = 1; return p_29; }
A_29 f_29(A_29 a_29) { A_29 b_29 = a_29; return b_29; }
int main() { A_29 x_29; return sizeof(A_29) + g_29(&x_29)->k_29; }
struct N_30; struct N_30 { N_30 *next; int v_30; }; struct M_30 { N_30 n_30; M_30 *m_30; }; int f_30(M_30 *p_30) { return p_30->m_30->n_30.v_30; }
struct A_31;
struct P_31 { A_31 *a_31; int get(); };
struct A_31 { int k_31; };
int P_31::get() { return a_31->k_31; }
struct A_32;
template<class T_32> int g_32(T_32 *p_32) { return p_32->k_32; }
int h_32(A_32 *a_32);
struct A_32 { int k_32; };
int h_32(A_32 *a_32) { return g_32(a_32); }
struct A_33;
template<class T_33> struct Q_33 { T_33 *p_33; int m_33() { return p_33->k_33; } };
Q_33<A_33> *q_33;
struct A_33 { int k_33; };
int h_33(A_33 *a_33) { Q_33<A_33> z_33; z_33.p_33 = a_33; return z_33.m_33(); }
struct A_34;
typedef A_34 B_34;
struct C_34 { B_34 b_34; };
struct A_34 { int k_34; };
struct A_35;
struct C_35 { static A_35 a_35; static int f_35(A_35); A_35 g_35(A_35); A_35 &r_35; };
struct A_35 { int k_35; };
A_35 C_35::a_35;
class A_36;
void f_36(A_36 *);
class A_36 { friend void f_36(A_36 *); int k_36; public: A_36() : k_36(0) {} };
void f_36(A_36 *p_36) { p_36->k_36 = 1; A_36 q_36; }
struct A_37;
auto l_37 = [](A_37 *p_37) { return p_37->k_37; };
struct A_37 { int k_37; };
struct A_38;
void f_38(A_38 *p_38) { p_38->k_38++; }
void g_38(A_38 *p_38) { int z_38 = p_38->k_38; }
struct A_38 { int k_38; };
enum E_39 : int; struct S_39 { E_39 e_39; }; enum E_39 : int { X1_39 };
struct A_40;
void f_40(A_40 *p_40) { A_40 &r_40 = *p_40; r_40.k_40 = 1; }
struct A_40 { int k_40; };
struct A_41;
int f_41(A_41 *p_41) { return (*p_41).k_41; }
struct A_41 { int k_41; };
struct A_42;
bool f_42(A_42 *p_42, A_42 *q_42) { return *p_42 == *q_42; }
struct A_42 { bool operator==(const A_42 &) const; };
struct A_43;
void h_43(A_43);
void f_43(A_43 *p_43) { h_43(*p_43); }
struct A_43 { int k_43; };
struct A_44;
int f_44(A_44 *p_44) { throw *p_44; }
struct A_44 { int k_44; };
struct A_45;
void f_45() { try { } catch (A_45 a_45) { } }
struct A_45 { int k_45; };
struct A_46;
struct B_46 { A_46 a_46 = {}; };
struct A_46 { int k_46; };
union U_47;
struct B_47 { U_47 a_47; };
union U_47 { int k_47; };
struct A_48;
typedef A_48 B_48;
struct C_48 { B_48 b_48; };
struct A_49;
void h_49(A_49);
void f_49(A_49 *p_49) { h_49(*p_49); }
struct A_50;
int a_50[sizeof(A_50)];
struct A_51;
void *f_51() { return new A_51; }
struct A_51 { int k_51; };
