// a member at fault and the uses of its record in C++ (1.6.214)
typedef struct S_1 { Unk a_1; int b_1; void g_1() { b_1 = zz; } } T_1;
int g_1(T_1 *p_1) {
 return p_1->b_1 + p_1->q_1; }
typedef struct S_2 { Unk a_2; int b_2; void g_2() { b_2 = a_2; } } T_2, *U_2;
int g_2(U_2 p_2) {
 p_2->g_2(); return p_2->a_2 + p_2->q_2; }
struct S_3 { int b_3 : 40; int c_3; };
int g_3(S_3 *p_3) {
 return p_3->b_3 + p_3->d_3; }
struct S_4 { int b_4 : -1; int c_4; };
int g_4(S_4 *p_4) {
 return p_4->b_4 + p_4->d_4; }
struct S_5 { int b_5 : 0; int c_5; };
int g_5(S_5 *p_5) {
 return p_5->b_5 + p_5->d_5; }
struct S_6 { double b_6 : 3; int c_6; };
int g_6(S_6 *p_6) {
 return p_6->b_6 + p_6->d_6; }
struct S_7 { int b_7 : 2.5; int c_7; };
int g_7(S_7 *p_7) {
 return p_7->b_7 + p_7->d_7; }
struct S_8 { int b_8[zz]; int c_8; };
int g_8(S_8 *p_8) {
 return p_8->b_8[0] + p_8->d_8; }
struct S_9 { int b_9[-1]; int c_9; };
int g_9(S_9 *p_9) {
 return p_9->b_9[0] + p_9->d_9; }
struct S_10 { int b_10; int b_10; int c_10; };
int g_10(S_10 *p_10) {
 return p_10->b_10 + p_10->d_10; }
struct S_11 { void b_11; int c_11; };
int g_11(S_11 *p_11) {
 return p_11->b_11 + p_11->d_11; }
struct S_12 { int b_12 : zz; int c_12; };
int g_12(S_12 *p_12) {
 return p_12->b_12 + p_12->d_12; }
int n_13; struct S_13 { int b_13 : n_13; int c_13; };
int g_13(S_13 *p_13) {
 return p_13->b_13 + p_13->d_13; }
struct S_14 { static int b_14 : 3; int c_14; };
int g_14(S_14 *p_14) {
 return p_14->b_14 + p_14->d_14; }
struct S_15 { int b_15 = zz; int c_15; };
int g_15(S_15 *p_15) {
 return p_15->b_15 + p_15->d_15; }
struct S_16 { S_16 b_16; int c_16; };
int g_16(S_16 *p_16) {
 return p_16->b_16 + p_16->d_16; }
typedef struct S_17 { Unk a_17; int b_17; } T_17;
int g_17(T_17 *p_17) {
 return p_17->q_17; }
typedef struct S_18 { Unk a_18; int b_18; } T_18;
int g_18(struct S_18 *p_18) {
 return p_18->q_18; }
typedef struct S_19 { Unk a_19; int b_19; } T_19;
int g_19(T_19 p_19) {
 return p_19.q_19; }
typedef struct S_20 { Unk a_20; int b_20; } T_20;
int g_20(T_20 p_20) {
 return p_20 + 1; }
typedef struct S_21 { Unk a_21; int b_21; } T_21;
T_21 q_21; int g_21(T_21 p_21) {
 T_21 k_21 = 3; return q_21; }
typedef struct S_22 { Unk *a_22; int b_22; } T_22;
int g_22(T_22 *p_22) {
 return p_22->q_22; }
typedef struct S_23 { int b_23; } T_23;
int g_23(T_23 *p_23) {
 return p_23->q_23; }
typedef struct S_24 { int b_24 : zz; } T_24;
int g_24(T_24 *p_24) {
 return p_24->b_24; }
struct S_25 { int b_25 : zz; };
int g_25(S_25 *p_25) {
 return p_25->b_25; }
struct S_26 { S_26 b_26; int c_26; } x_26;
int g_26(S_26 *p_26) {
 return p_26->c_26 + zz; }
struct S_27 { S_27 b_27[2]; int c_27; };
int g_27(S_27 *p_27) {
 return p_27->c_27 + p_27->d_27; }
struct Q_28; struct S_28 { Q_28 b_28; int c_28; };
int g_28(S_28 *p_28) {
 return p_28->c_28 + p_28->d_28; }
struct Q_29; struct S_29 { Q_29 b_29; int c_29; void f_29() {} };
int g_29(S_29 *p_29) {
 p_29->f_29(); return p_29->c_29 + p_29->d_29; }
struct S_30 { S_30 b_30; int c_30; void f_30() { c_30 = zz; } };
int g_30(S_30 *p_30) {
 p_30->f_30(); return p_30->c_30 + p_30->d_30; }
class S_31 { S_31 b_31; public: int c_31; };
int g_31(S_31 *p_31) {
 return p_31->c_31 + p_31->d_31; }
struct Q_32 { virtual void f_32() = 0; }; struct S_32 { Q_32 b_32; int c_32; };
int g_32(S_32 *p_32) {
 return p_32->c_32 + p_32->d_32; }
struct S_33 { int &b_33; int c_33; };
int g_33(S_33 *p_33) {
 return p_33->c_33 + p_33->d_33; }
S_33 s_33;
struct S_34 { auto b_34 = 3; int c_34; };
int g_34(S_34 *p_34) {
 return p_34->c_34 + p_34->d_34; }
S_34 s_34;
struct S_35 : S_35 { int c_35; };
int g_35(S_35 *p_35) {
 return p_35->c_35 + p_35->d_35; }
struct S_36 { int b_36[-1]; int c_36; };
struct S_37 { int b_37[-1]; int c_37; void f_37(); };
struct S_38 { int c_38; int b_38[-1]; };
struct S_39 { int c_39; int b_39[-1]; } x_39;
union S_40 { int c_40; int b_40[-1]; };
struct S_41 { int c_41; int b_41[2][-1]; };
struct S_42 { int c_42; int b_42[-1], d_42[-2]; };
struct S_43 { int c_43; int b_43[-1];
 int d_43[-1]; };
struct S_44 { int c_44; int b_44[3 - 5]; };
template <int N_45> struct S_45 { int c_45; int b_45[N_45]; }; S_45<-1> x_45;
template <class T_46> struct S_46 { T_46 c_46; int b_46[-1]; }; S_46<int> x_46;
struct S_47 { int c_47; int b_47[sizeof(int) == 4 ? -1 : 1]; } x_47;
constexpr int k_48() { return -2; } struct S_48 { int c_48; int b_48[k_48()]; } x_48;
void f_49() { struct S_49 { int c_49; int b_49[-1]; } x_49; x_49.c_49 = zz; }
struct S_50 { struct Q_50 { int b_50[-1]; } q_50; int e_50; } x_50;
struct S_51 { static int b_51[-1]; int e_51; } x_51;
