#include <stdio.h>
struct A_1 { unsigned m_1 : 13; } __attribute__((packed)); struct A_1 a_1 = {7973};
struct B_1 { char c_1; unsigned m_1 : 13; } __attribute__((packed)); struct B_1 b_1 = {1, 7973};
struct C_1 { unsigned m_1 : 13; char c_1; } __attribute__((packed)); struct C_1 c_1 = {7973, 2};
struct D_1 { unsigned m_1 : 13 __attribute__((packed)); }; struct D_1 d_1 = {7973};
int main_1(void) { printf("%u %u %u %u %zu %zu %zu %zu\n", a_1.m_1, b_1.m_1, c_1.m_1, d_1.m_1, sizeof a_1, sizeof b_1, sizeof c_1, sizeof d_1); return 0; }
union U_2 { int a_2 : 14; }; union U_2 u_2 = {7973};
union V_2 { int a_2 : 14; short b_2; }; union V_2 v_2 = {7973};
union W_2 { long long a_2 : 40; char b_2; }; union W_2 w_2 = {0x1234567890LL};
union X_2 { char : 3; unsigned long : 0; long long a_2 : 14; short b_2; }; union X_2 x_2 = {7973};
union Y_2 { char c_2; int a_2 : 14; }; union Y_2 y_2 = {.a_2 = 7973}; struct S_2 { union V_2 v_2; int k_2; } s_2 = {{7973}, 5}; static union Y_2 ya_2[2] = {{.a_2 = 7973}, {.a_2 = -2}};
int main_2(void) { union X_2 lx_2 = {7973}; static union X_2 sx_2 = {7973}; printf("%d %d %llx %d %d %d %d %d %d %d\n", u_2.a_2, v_2.a_2, (long long)w_2.a_2, (int)x_2.a_2, y_2.a_2, s_2.v_2.a_2, ya_2[0].a_2, ya_2[1].a_2, (int)lx_2.a_2, (int)sx_2.a_2); return 0; }
union U_3 { int a_3 : 4; unsigned b_3; }; union U_3 u_3 = {-1}; union V_3 { unsigned a_3 : 5; unsigned char b_3[4]; }; union V_3 v_3 = {31}; union W_3 { _Bool a_3 : 1; unsigned b_3; }; union W_3 w_3 = {5}; union T_3 { long a_3 : 33; unsigned long b_3; }; static union T_3 t_3 = {-3}; static union T_3 t2_3 = {.b_3 = 77};
struct S_3 { char c_3; union { char : 2; int a_3 : 7; short s_3; }; } s_3 = {1, {-5}};
int main_3(void) { union U_3 lu_3 = {-1}; static union U_3 su_3 = {-2}; union U_3 au_3[2] = {{-1}, {3}}; printf("%x %d %x %x %lx %lx %d %hx %x %x %x %x\n", u_3.b_3, u_3.a_3, v_3.b_3[0] + v_3.b_3[1] * 256, w_3.b_3, t_3.b_3, t2_3.b_3, s_3.a_3, (unsigned short)s_3.s_3, lu_3.b_3 & 15, su_3.b_3, au_3[0].b_3 & 15, au_3[1].b_3 & 15); return 0; }
union P_4 { long long a_4 : 14; } __attribute__((packed)); union P_4 p_4 = {-2}, pa_4[3] = {{1}, {7973}, {-1}}; struct Q_4 { char c_4; union P_4 p_4; short s_4; } q_4 = {1, {5}, 7};
union R_4 { _Bool b_4 : 1; int k_4; } r_4 = {1}, r2_4 = {0.5}; union F_4 { int a_4 : 9; float f_4; } f_4 = {85.5};
int main_4(void) { printf("%zu %d %d %d %d %d %d %d %d %d %d\n", sizeof p_4, (int)p_4.a_4, (int)pa_4[0].a_4, (int)pa_4[1].a_4, (int)pa_4[2].a_4, q_4.c_4, (int)q_4.p_4.a_4, q_4.s_4, r_4.k_4, r2_4.k_4, f_4.a_4); return 0; }
union U_5 { long m_5[3]; char c_5; }; union U_5 u1_5 = {7, 8, 9}; union U_5 ua_5[3] = {{{2, 1}}, {7, 7, 2}, {5}}; struct P_5 { int a_5, b_5; }; union V_5 { struct P_5 p_5; double d_5; }; union V_5 v1_5 = {3, 4}; union V_5 va_5[2] = {{{1, 2}}, {5, 6}}; union V_5 vf_5[2] = {1, 2, 3, 4};
struct S_5 { int k_5; union V_5 v_5; short s_5; } s1_5 = {1, 2, 3, 4}, s2_5 = {1, {2, 3}, 4}, s3_5 = {1, {{2, 3}}, 4}; union W_5 { char s_5[6]; int i_5; }; union W_5 w1_5 = {"abc"}, w2_5 = {{"de"}}, w3_5 = {'x', 'y'}; union X_5 { union V_5 v_5; int q_5; }; union X_5 x1_5 = {1, 2}, x2_5 = {{3, 4}}, x3_5 = {{{5, 6}}};
union Y_5 { int a_5[2][2]; int z_5; }; union Y_5 y1_5 = {{1, 2}, {3, 4}}; union Y_5 y2_5 = {1, 2, 3, 4}; union Y_5 y3_5 = {{{1, 2}, {3, 4}}}; static struct P_5 gp_5 = {8, 9}; union Z_5 { long double l_5[2]; } z1_5[] = {{33.5L, 64.25L}, {{1.5L}}}; struct T_5 { union U_5 u_5; int e_5; } t1_5[2] = {{1, 2, 3, 4}, {{{5}}, 6}};
int main_5(void) {
  printf("%ld %ld %ld %ld %ld %ld %ld %ld\n", u1_5.m_5[0], u1_5.m_5[1], u1_5.m_5[2], ua_5[0].m_5[1], ua_5[1].m_5[0], ua_5[1].m_5[2], ua_5[2].m_5[0], ua_5[2].m_5[1]); printf("%d %d %d %d %d %d %d %d\n", v1_5.p_5.a_5, v1_5.p_5.b_5, va_5[1].p_5.a_5, va_5[1].p_5.b_5, vf_5[0].p_5.b_5, vf_5[1].p_5.a_5, vf_5[1].p_5.b_5, (int)sizeof vf_5);
  printf("%d %d %d %d | %d %d %d | %d %d %d\n", s1_5.k_5, s1_5.v_5.p_5.a_5, s1_5.v_5.p_5.b_5, s1_5.s_5, s2_5.v_5.p_5.a_5, s2_5.v_5.p_5.b_5, s2_5.s_5, s3_5.v_5.p_5.a_5, s3_5.v_5.p_5.b_5, s3_5.s_5); printf("%s %s %s\n", w1_5.s_5, w2_5.s_5, w3_5.s_5); printf("%d %d %d %d\n", x1_5.v_5.p_5.b_5, x2_5.v_5.p_5.a_5, x2_5.v_5.p_5.b_5, x3_5.v_5.p_5.b_5);
  printf("%d %d %d %d\n", y1_5.a_5[1][1], y1_5.a_5[0][1], y2_5.a_5[1][0], y3_5.a_5[1][1]); printf("%Lg %Lg %Lg\n", z1_5[0].l_5[0], z1_5[0].l_5[1], z1_5[1].l_5[0]); printf("%ld %d %ld %d\n", t1_5[0].u_5.m_5[2], t1_5[0].e_5, t1_5[1].u_5.m_5[0], t1_5[1].e_5);
  union U_5 a_5 = {7, 8, 9}; union V_5 b_5 = {3, 4}; struct S_5 c_5 = {1, 2, 3, 4}; union X_5 d_5 = {1, 2}; union Y_5 e_5 = {1, 2, 3, 4}; union V_5 f_5 = {gp_5}; union V_5 g_5[2] = {gp_5, 1, 2}; static union U_5 h = {4, 5, 6}; union W_5 i_5 = {'x', 'y'}; struct T_5 j_5[2] = {{1, 2, 3, 4}, {{{5}}, 6}}; int k_5 = 3; union V_5 l_5 = {k_5, k_5 + 1};
  printf("%ld %ld %d %d %d %d %d %d %d %d %d %d %ld %s %ld %d %d\n", a_5.m_5[1], a_5.m_5[2], b_5.p_5.a_5, b_5.p_5.b_5, c_5.v_5.p_5.b_5, c_5.s_5, d_5.v_5.p_5.b_5, e_5.a_5[1][1], f_5.p_5.b_5, g_5[0].p_5.b_5, g_5[1].p_5.b_5, g_5[1].p_5.a_5, h.m_5[2], i_5.s_5, j_5[0].u_5.m_5[2], j_5[0].e_5, l_5.p_5.b_5);
  return 0; }
int main(void) { printf("1: "); printf(" = %d\n", main_1()); printf("2: "); printf(" = %d\n", main_2()); printf("3: "); printf(" = %d\n", main_3()); printf("4: "); printf(" = %d\n", main_4()); printf("5: "); printf(" = %d\n", main_5()); return 0; }
