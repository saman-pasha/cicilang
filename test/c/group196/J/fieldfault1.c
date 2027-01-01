// a member at fault and the uses of its record (1.6.214)
struct S_1 { int b_1 : 40; int c_1; };
int g_1(S_1 *p_1) {
 return p_1->b_1 + p_1->d_1; }
struct S_2 { int b_2 : -1; int c_2; };
int g_2(S_2 *p_2) {
 return p_2->b_2 + p_2->d_2; }
struct S_3 { int b_3 : 0; int c_3; };
int g_3(S_3 *p_3) {
 return p_3->b_3 + p_3->d_3; }
struct S_4 { double b_4 : 3; int c_4; };
int g_4(S_4 *p_4) {
 return p_4->b_4 + p_4->d_4; }
struct S_5 { int b_5 : 2.5; int c_5; };
int g_5(S_5 *p_5) {
 return p_5->b_5 + p_5->d_5; }
struct S_6 { int b_6[zz]; int c_6; };
int g_6(S_6 *p_6) {
 return p_6->b_6[0] + p_6->d_6; }
struct S_7 { int b_7[-1]; int c_7; };
int g_7(S_7 *p_7) {
 return p_7->b_7[0] + p_7->d_7; }
struct S_8 { int b_8; int b_8; int c_8; };
int g_8(S_8 *p_8) {
 return p_8->b_8 + p_8->d_8; }
struct S_9 { void b_9; int c_9; };
int g_9(S_9 *p_9) {
 return p_9->b_9 + p_9->d_9; }
struct S_10 { int f_10()[3]; int c_10; };
int g_10(S_10 *p_10) {
 return p_10->f_10() + p_10->d_10; }
struct S_11 { int b_11 : zz; int c_11; };
int g_11(S_11 *p_11) {
 return p_11->b_11 + p_11->d_11; }
int n_12; struct S_12 { int b_12 : n_12; int c_12; };
int g_12(S_12 *p_12) {
 return p_12->b_12 + p_12->d_12; }
struct S_13 { static int b_13 : 3; int c_13; };
int g_13(S_13 *p_13) {
 return p_13->b_13 + p_13->d_13; }
struct S_14 { int b_14 = zz; int c_14; };
int g_14(S_14 *p_14) {
 return p_14->b_14 + p_14->d_14; }
struct S_15 { S_15 b_15; int c_15; };
int g_15(S_15 *p_15) {
 return p_15->b_15 + p_15->d_15; }
struct S_16 { int b_16[2] = {1, 2}; int c_16; };
int g_16(struct S_16 *p_16) {
 return p_16->b_16[0] + p_16->c_16 + p_16->d_16; }
struct S_17 { int f_17() { return 1; } int c_17; };
int g_17(struct S_17 *p_17) {
 return p_17->d_17; }
struct S_18 { int f_18(void) { return 1; }; int c_18; };
int g_18(struct S_18 *p_18) {
 return p_18->d_18 + p_18->c_18; }
struct S_19 { int f_19(void) { return 1; }
 int c_19; int d_19; };
int g_19(struct S_19 *p_19) {
 return p_19->d_19 + p_19->c_19; }
struct S_20 { void (*f_20)(int) = 0; int c_20; };
int g_20(struct S_20 *p_20) {
 p_20->f_20(3); return p_20->d_20 + p_20->c_20; }
struct S_21 { int c_21; int f_21(int a_21) { return c_21; } int d_21; };
int g_21(struct S_21 *p_21) {
 return p_21->d_21 + p_21->c_21; }
