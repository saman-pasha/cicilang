// a typedef and a declarator with no semicolon before a type's name in C++ (1.6.214)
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
 typedef int T_3, *U_3
 T_3 w_3;
 U_3 p_3 = &w_3;
 p_3 = zz; }
typedef int T_4
T_4 w_4;
void f_4(int n_4) {
 T_4 k_4 = zz;
 w_4 = 3;
 n_4 = zz
 }
void f_5(int n_5) {
 typedef int T_5
 T_5 *w_5;
 w_5 = zz; }
void f_6(int n_6) {
 typedef int T_6[3]
 T_6 w_6;
 w_6[0] = zz; }
void f_7(int n_7) {
 typedef int (*T_7)(int)
 T_7 w_7;
 w_7 = zz; }
typedef struct S_8 { int a_8; } T_8
T_8 w_8;
int g_8(T_8 *p_8) {
 return p_8->a_8 + zz; }
typedef enum { A_9, B_9 } T_9
T_9 w_9;
int g_9(T_9 p_9) {
 return p_9 == A_9; }
typedef struct S_10 { int a_10; } T_10, *P_10
T_10 w_10;
int g_10(P_10 p_10) {
 return p_10->a_10 + zz; }
typedef int U_11; x_11 U_11 y_11;
int g_11(void) { return y_11 + zz; }
x_12 U_12 y_12;
int g_12(void) { return y_12 + zz; }
typedef int U_13; typedef x_13 U_13 y_13;
int g_13(void) { return y_13 + zz; }
typedef x_14 U_14 *y_14;
int g_14(U_14 a_14) { return y_14 + zz; }
typedef x_15 U_15
U_15 y_15;
int g_15(U_15 a_15) { return y_15 + zz; }
typedef int U_16; void f_16(void) { x_16 U_16 y_16;
 y_16 = zz; }
void f_17(void) { x_17 U_17 y_17;
 y_17 = zz; }
void f_18(void) { typedef x_18 U_18 y_18;
 y_18 = zz; U_18 a_18 = "a"; }
typedef struct S_19 { int a_19; } *T_19
T_19 y_19;
int g_19(T_19 p_19) { return p_19->a_19 + y_19->a_19; }
typedef struct S_20 { int a_20; } T_20[2]
T_20 y_20;
int g_20(T_20 p_20) { return p_20->a_20 + y_20->a_20; }
typedef struct S_21 { int a_21; } T_21, *P_21
T_21 y_21;
int g_21(P_21 p_21) { return p_21->a_21 + y_21.a_21 + zz; }
typedef int *T_22
T_22 y_22;
int g_22(T_22 p_22) { return *p_22 + *y_22 + zz; }
typedef int T_23[2]
T_23 y_23;
int g_23(T_23 p_23) { return *p_23 + *y_23 + zz; }
typedef int T_24, *P_24
T_24 y_24;
int g_24(P_24 p_24) { return *p_24 + y_24 + zz; }
struct S_25 { int a_25; } *t_25
int y_25;
int g_25(void) { return t_25->a_25 + y_25 + zz; }
struct S_26 { int a_26; } t_26, u_26
int y_26;
int g_26(void) { return t_26.a_26 + y_26 + zz; }
struct S_27 { int a_27; } t_27 = {1}
int y_27;
int g_27(void) { return t_27.a_27 + y_27 + zz; }
struct S_28 { int a_28; } t_28
struct S_28 y_28;
int g_28(void) { return t_28.a_28 + y_28.a_28 + zz; }
typedef int T_29; void f_29(int n_29) {
 int x_29
 T_29 w_29;
 w_29 = zz; }
typedef int T_30; int x_30
T_30 w_30;
void f_30(int n_30) {
 w_30 = zz; }
#include <stddef.h>
void f_31(int n_31) {
 int x_31
 size_t w_31;
 w_31 = zz; }
#include <stddef.h>
int x_32
size_t w_32;
void f_32(int n_32) {
 w_32 = zz; }
typedef int T_33; void f_33(int n_33) {
 int x_33[2]
 T_33 w_33;
 w_33 = zz; }
typedef int T_34; void f_34(int n_34) {
 int x_34 = 3
 T_34 w_34;
 w_34 = zz; }
typedef int T_35; void f_35(int n_35) {
 int *x_35
 T_35 *w_35;
 w_35 = zz; }
typedef int T_36; void f_36(int n_36) {
 int x_36
 U_36 w_36;
 w_36 = zz; }
void f_37(int n_37) {
 int x_37
 w_37 = 3; w_37 = 3;
 n_37 = zz; }
