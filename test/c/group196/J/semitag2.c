// a typedef and a declarator with no semicolon before a type's name (1.6.214)
void f_1(int n_1) {
 typedef int T_1
 T_1 w_1;
 w_1 = zz; }
void f_2(int n_2) {
 typedef int T_2
 T_2 w_2 = 3;
 n_2 = w_2; T_2 *p_2 = &w_2
 p_2 = &zz; }
void f_3(int n_3) {
 using T_3 = int
 T_3 w_3 = 3;
 n_3 = w_3; T_3 *p_3 = &w_3
 p_3 = &zz; }
void f_4(int n_4) {
 typedef int T_4, *U_4
 T_4 w_4;
 U_4 p_4 = &w_4;
 p_4 = zz; }
typedef int T_5
T_5 w_5;
void f_5(int n_5) {
 T_5 k_5 = zz;
 w_5 = 3;
 n_5 = zz
 }
void f_6(int n_6) {
 typedef struct S_6 { int a_6; } T_6
 T_6 w_6;
 w_6 = zz; }
void f_7(int n_7) {
 typedef int T_7
 T_7 *w_7;
 w_7 = zz; }
void f_8(int n_8) {
 typedef int T_8[3]
 T_8 w_8;
 w_8[0] = zz; }
void f_9(int n_9) {
 typedef int (*T_9)(int)
 T_9 w_9;
 w_9 = zz; }
typedef struct S_10 { int a_10; } T_10
T_10 w_10;
int g_10(T_10 *p_10) {
 return p_10->a_10 + zz; }
typedef enum { A_11, B_11 } T_11
T_11 w_11;
int g_11(T_11 p_11) {
 return p_11 == A_11; }
typedef struct S_12 { int a_12; } T_12, *P_12
T_12 w_12;
int g_12(P_12 p_12) {
 return p_12->a_12 + zz; }
typedef int U_13; x_13 U_13 y_13;
int g_13(void) { return y_13 + zz; }
x_14 U_14 y_14;
int g_14(void) { return y_14 + zz; }
typedef int U_15; typedef x_15 U_15 y_15;
int g_15(void) { return y_15 + zz; }
typedef x_16 U_16 *y_16;
int g_16(U_16 a_16) { return y_16 + zz; }
typedef x_17 U_17
U_17 y_17;
int g_17(U_17 a_17) { return y_17 + zz; }
typedef int U_18; void f_18(void) { x_18 U_18 y_18;
 y_18 = zz; }
void f_19(void) { x_19 U_19 y_19;
 y_19 = zz; }
void f_20(void) { typedef x_20 U_20 y_20;
 y_20 = zz; U_20 a_20 = "a"; }
typedef struct S_21 { int a_21; } *T_21
T_21 y_21;
int g_21(T_21 p_21) { return p_21->a_21 + y_21->a_21; }
typedef struct S_22 { int a_22; } T_22[2]
T_22 y_22;
int g_22(T_22 p_22) { return p_22->a_22 + y_22->a_22; }
typedef struct S_23 { int a_23; } T_23, *P_23
T_23 y_23;
int g_23(P_23 p_23) { return p_23->a_23 + y_23.a_23 + zz; }
typedef int *T_24
T_24 y_24;
int g_24(T_24 p_24) { return *p_24 + *y_24 + zz; }
typedef int T_25[2]
T_25 y_25;
int g_25(T_25 p_25) { return *p_25 + *y_25 + zz; }
typedef int T_26, *P_26
T_26 y_26;
int g_26(P_26 p_26) { return *p_26 + y_26 + zz; }
struct S_27 { int a_27; } *t_27
int y_27;
int g_27(void) { return t_27->a_27 + y_27 + zz; }
struct S_28 { int a_28; } t_28, u_28
int y_28;
int g_28(void) { return t_28.a_28 + y_28 + zz; }
struct S_29 { int a_29; } t_29 = {1}
int y_29;
int g_29(void) { return t_29.a_29 + y_29 + zz; }
struct S_30 { int a_30; } t_30
struct S_30 y_30;
int g_30(void) { return t_30.a_30 + y_30.a_30 + zz; }
typedef int T_31; void f_31(int n_31) {
 int x_31
 T_31 w_31;
 w_31 = zz; }
typedef int T_32; int x_32
T_32 w_32;
void f_32(int n_32) {
 w_32 = zz; }
#include <stddef.h>
void f_33(int n_33) {
 int x_33
 size_t w_33;
 w_33 = zz; }
#include <stddef.h>
int x_34
size_t w_34;
void f_34(int n_34) {
 w_34 = zz; }
typedef int T_35; void f_35(int n_35) {
 int x_35[2]
 T_35 w_35;
 w_35 = zz; }
typedef int T_36; void f_36(int n_36) {
 int x_36 = 3
 T_36 w_36;
 w_36 = zz; }
typedef int T_37; void f_37(int n_37) {
 int *x_37
 T_37 *w_37;
 w_37 = zz; }
typedef int T_38; void f_38(int n_38) {
 int x_38
 U_38 w_38;
 w_38 = zz; }
void f_39(int n_39) {
 int x_39
 w_39 = 3; w_39 = 3;
 n_39 = zz; }
