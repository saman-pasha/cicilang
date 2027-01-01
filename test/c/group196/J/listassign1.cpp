// a braced list on the right of an assignment, simple and compound, to a scalar, to an aggregate and to a class, as an operand of another operator, and in a return of no value (1.6.214)
int k_1; void f_1() {
 k_1 = {1, 2}; }
int k_2; void f_2() {
 k_2 = {1.5};
 float x_2; x_2 = {1e60}; char c_2; c_2 = {300}; k_2 = {3000000000}; }
int k_3; void f_3(int *p_3) {
 k_3 = {{1}};
 k_3 = {{{1}}};
 p_3[0] = {{4}};
 *p_3 = {k_3};
 bool b_3; b_3 = {k_3}; b_3 = {p_3}; }
struct S_4 { int a_4, b_4; }; void f_4(S_4 s_4, int k_4) {
 k_4 = {s_4};
 k_4 = {s_4, 1}; }
struct S_5 { int a_5, b_5; }; void f_5(S_5 s_5, int k_5) {
 s_5 = {"a"};
 s_5 = {1, 2, 3};
 s_5 = {k_5, 2.5}; s_5 = {{1}, 2}; s_5 = {1, {2, 3}}; }
void h3_6() { return {}; }
void h4_7() { return {1}; }
int k_8; void f_8(int *p_8) {
 k_8 += {1};
 k_8 += {1, 2};
 k_8 = k_8 + {1}; }
enum E_9 { A_9 }; void f_9(E_9 e_9, long l_9) {
 e_9 = {A_9};
 e_9 = {0};
 e_9 = {A_9, A_9};
 int k_9; k_9 = {A_9}; k_9 = {l_9}; k_9 = {'a'}; unsigned u_9; u_9 = {-1}; }
struct S_10 { int m_10; int *q_10; }; void f_10(S_10 &s_10, S_10 *t_10) {
 s_10.m_10 = {1, 2};
 t_10->q_10 = {1};
 t_10->m_10 = {2.5};
 t_10->q_10 = {nullptr, nullptr}; }
int g_11(int *p_11) { int a_11[3];
 a_11 = {1, 2, 3};
 a_11 = {};
 a_11 = 1;
 return 0; }
struct S_12 { int m_12; S_12 &operator+=(int); S_12 &operator-=(S_12); void operator[](S_12); void operator()(S_12); }; bool operator==(S_12, S_12); struct V_12 { void operator*=(S_12); };
void f_12(S_12 s_12, V_12 v_12) {
 s_12 += {1};
 s_12 -= {1};
 s_12[{1}];
 s_12({1});
 v_12 *= {1};
 s_12 == {1}; }
int k_13; void f_13(int *p_13) {
 k_13 = {p_13};
 p_13 = {k_13}; p_13 = {p_13, p_13}; double d_13; d_13 = {k_13}; k_13 = {d_13}; d_13 += {k_13}; k_13 -= {d_13}; short h_13; h_13 += {k_13}; h_13 *= {3}; h_13 &= {70000}; }
struct S_14 { int a_14; const char *b_14; double d_14; }; struct D_14 { S_14 s_14; int k_14; }; struct V_14 { V_14(int); V_14(int, int); }; void f_14(S_14 s_14, D_14 d_14, V_14 v_14, int *p_14) {
 s_14 = {1, "a", 2};
 s_14 = {1, 2};
 s_14 = {p_14};
 d_14 = {{1, "a", 2.0}, 3};
 d_14 = {1, "a", 2.0, 3};
 d_14 = {1, 2, 3, 4};
 v_14 = {1}; v_14 = {1, 2}; v_14 = {"a"}; v_14 = {1, 2, 3};
 s_14 = {s_14}; d_14 = {s_14, 1}; }
union U_15 { int i_15; const char *p_15; }; struct A_15 { int v_15[2]; int w_15; }; void f_15(U_15 u_15, A_15 a_15) {
 u_15 = {1};
 u_15 = {"a"};
 u_15 = {1, 2};
 a_15 = {1, 2, 3};
 a_15 = {{1, 2}, 3};
 a_15 = {1, 2, 3, 4};
 a_15 = {{1, 2, 3}, 3};
 a_15 = {"ab", 1}; }
int k_16; int f_16(int a_16, int b_16) {
 int c_16 = a_16 + {1};
 f_16(a_16 * {2}, 3);
 return a_16 - {1}; }
int y_16 = 3 + {1};
int z_16 = k_16 ? {1} : 2;
int w_16 = k_16 ? 1 : {2};
template <class T_17> void f_17(T_17 t_17, int k_17) {
 t_17 = {1, 2};
 k_17 = {1, 2};
 k_17 += {1};
 t_17 += {1};
 k_17 = k_17 + {1};
 k_17 = {"a"};
 t_17 = {}; }
void g_17() { f_17(1, 2); }
void f_18(bool b_18, char c_18, float x_18, long l_18, unsigned char u_18) {
 b_18 = {1}; b_18 = {2}; b_18 = {l_18}; c_18 = {l_18}; c_18 = {'a'}; x_18 = {1}; x_18 = {l_18}; x_18 = {1.1}; l_18 = {x_18}; l_18 = {1ul}; l_18 = {18446744073709551615ul}; u_18 = {-1}; u_18 = {255}; u_18 += {1}; b_18 |= {true}; }
auto l_19 = [](int a_19) -> void {
 return 1; };
auto m_19 = [](int a_19) -> void {
 return {}; };
auto n_19 = [](int a_19) -> void {
 return {1, 2}; };
struct S_20 { void m_20() {
 return {}; } S_20() {
 return {}; } ~S_20() {
 return {1}; } S_20(int) {
 return 1; } };
template <class T_21> T_21 h_21(int) {
 return {}; }
void r_21() { h_21<void>(1); h_21<int>(2); }
void f_22() { long l_22 = {18446744073709551615ul};
 int i_22 = {4294967295ul}; int j_22 = {3000000000}; long k_22; k_22 = {9223372036854775808ul}; }
struct V_23 { V_23(int); V_23(int, int); }; void f_23(V_23 v_23, int k_23) {
 v_23 = {1}; v_23 = {1, 2};
 v_23 = {"a"};
 v_23 = {1, 2, 3};
 v_23 = {k_23, nosuch};
 v_23 = {v_23}; v_23 = {}; }
struct V_24 { explicit V_24(int); V_24(int, int); }; void f_24(V_24 v_24, int k_24) {
 v_24 = {1};
 v_24 = {1, 2};
 v_24 = {v_24}; }
class P_25 { P_25(int); public: P_25(int, int); }; void f_25(P_25 v_25, int k_25) {
 v_25 = {1};
 v_25 = {1, 2}; }
