#include <cstdio>
#include <utility>
extern "C" int printf(const char *, ...);
struct T_1 { int id_1; T_1(int i_1) : id_1(i_1) { printf("+%d ", i_1); } T_1(const T_1 &o_1) : id_1(o_1.id_1 + 100) { printf("c%d ", id_1); } ~T_1() { printf("-%d ", id_1); } int v_1() const { return id_1; } };
bool yes_1() { return false; } const T_1 &pass_1(const T_1 &t_1) { return t_1; } int use_1(const T_1 &a_1, int b_1) { return a_1.id_1 + b_1; }
int main_1() {
  printf("%d\n", pass_1((yes_1() ? throw T_1(1) : T_1(2))).id_1);
  printf("%d\n", pass_1(yes_1() ? throw T_1(1) : T_1(3)).id_1);
  printf("%d\n", use_1((yes_1() ? throw T_1(1) : T_1(4)), 5));
  printf("%d\n", (yes_1() ? throw 7 : T_1(6)).v_1());
  printf("%d\n", (yes_1() ? T_1(8) : T_1(9)).v_1());
  const T_1 &r_1 = yes_1() ? throw 1 : T_1(10); printf("%d\n", r_1.id_1);
  T_1 a_1 = yes_1() ? throw 1 : T_1(11); printf("%d\n", a_1.id_1);
  T_1 b_1(yes_1() ? throw T_1(1) : T_1(12)); printf("%d\n", b_1.id_1);
  T_1 &&q_1 = (yes_1() ? throw T_1(1) : T_1(13)); printf("%d\n", q_1.id_1);
  T_1 c_1(14); const T_1 &s_1 = yes_1() ? throw T_1(1) : c_1; printf("%d %d\n", s_1.id_1, &s_1 == &c_1);
  try { (void)(yes_1() ? T_1(1) : throw T_1(15)); } catch (T_1 &t_1) { printf("caught %d\n", t_1.id_1); }
  try { pass_1(yes_1() ? T_1(1) : throw T_1(15)); } catch (T_1 &t_1) { printf("caught %d\n", t_1.id_1); }
  printf("%d\n", pass_1((1, yes_1() ? throw T_1(1) : T_1(16))).id_1);
  return 0; }
bool yes_2() { return false; } struct P_2 { int a_2, b_2; };
int main_2() {
  int x_2 = 3, y_2 = 4; (yes_2() ? throw 1 : x_2) = 5; (yes_2() ? y_2 : x_2)++; int &r_2 = yes_2() ? throw 1 : y_2; r_2 = 9; printf("%d %d\n", x_2, y_2);
  P_2 p_2{1, 2}; (yes_2() ? throw 1 : p_2).b_2 = 7; P_2 &q_2 = !yes_2() ? p_2 : throw 2; q_2.a_2 = 8; printf("%d %d\n", p_2.a_2, p_2.b_2); int a_2[2] = {1, 2}; (yes_2() ? throw 1 : a_2)[1] = 6; printf("%d %zu\n", a_2[1], sizeof(yes_2() ? throw 1 : a_2));
  printf("%d\n", (yes_2() ? throw 1 : P_2{3, 4}).b_2); const P_2 &z_2 = yes_2() ? throw 1 : P_2{5, 6}; printf("%d\n", z_2.b_2); auto &&w_2 = yes_2() ? throw 1 : x_2; w_2 = 77; printf("%d\n", x_2);
  return 0; }
struct T_3 { int id_3; T_3(int i_3) : id_3(i_3) { printf("+%d ", i_3); } T_3(const T_3 &o_3) : id_3(o_3.id_3 + 100) { printf("c%d ", id_3); } T_3(T_3 &&o_3) : id_3(o_3.id_3 + 200) { o_3.id_3 = 0; printf("m%d ", id_3); } ~T_3() { printf("-%d ", id_3); } explicit operator bool() const { printf("b%d ", id_3); return id_3 & 1; } int v_3() const { printf("v%d ", id_3); return id_3; } const T_3 &self_3() const { return *this; } };
int n_3 = 0; bool yes_3() { return (++n_3 * 7 / 3) & 1; } T_3 mk_3(int i_3) { return T_3(i_3); }
int main_3() {
  for (int i_3 = 0; i_3 < 4; i_3++) { bool b_3 = bool(yes_3() ? (yes_3() ? mk_3(1) : T_3(2)) : mk_3(3)); printf("%d\n", b_3); }
  for (int i_3 = 0; i_3 < 4; i_3++) { int k_3 = (yes_3() ? (yes_3() ? T_3(4) : T_3(5)) : T_3(6)).v_3(); printf("%d\n", k_3); }
  for (int i_3 = 0; i_3 < 4; i_3++) { int k_3 = (yes_3() ? (yes_3() ? mk_3(4) : mk_3(5)) : (yes_3() ? mk_3(6) : mk_3(7))).v_3(); printf("%d\n", k_3); }
  T_3 a_3(20); for (int i_3 = 0; i_3 < 4; i_3++) { int k_3 = (yes_3() ? (yes_3() ? a_3 : T_3(8)) : mk_3(9)).v_3(); printf("%d\n", k_3); }
  for (int i_3 = 0; i_3 < 4; i_3++) { if (bool(yes_3() ? [t_3 = T_3(10)](T_3 p_3) { return yes_3() ? t_3 : p_3; }(T_3(11)) : (yes_3() ? a_3 : mk_3(12)))) printf("T\n"); else printf("F\n"); }
  for (int i_3 = 0; i_3 < 4; i_3++) { int k_3 = (yes_3() ? a_3 : (yes_3() ? std::move(a_3) : T_3(13))).self_3().id_3; printf("%d\n", k_3); }
  for (int i_3 = 0; i_3 < 4; i_3++) { const T_3 &r_3 = (yes_3() ? (yes_3() ? mk_3(14) : T_3(15)) : mk_3(16)); printf("%d\n", r_3.id_3); }
  for (int i_3 = 0; i_3 < 4; i_3++) { bool c_3 = yes_3() && bool(yes_3() ? T_3(17) : mk_3(18)) || !(yes_3() ? mk_3(19) : T_3(21)); printf("%d\n", c_3); }
  return 0; }
struct T_4 { int id_4; T_4(int i_4) : id_4(i_4) { printf("+%d ", i_4); } T_4(const T_4 &o_4) : id_4(o_4.id_4 + 100) { printf("c%d ", id_4); } T_4(T_4 &&o_4) : id_4(o_4.id_4 + 200) { o_4.id_4 = 0; printf("m%d ", id_4); } ~T_4() { printf("-%d ", id_4); } explicit operator bool() const { printf("b%d ", id_4); return id_4 & 1; } int v_4() const { printf("v%d ", id_4); return id_4; } const T_4 &self_4() const { return *this; } };
int n_4 = 0; bool yes_4() { return (++n_4 * 7 / 3) & 1; } T_4 mk_4(int i_4) { return T_4(i_4); }
int main_4() { T_4 k_4(50);
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? T_4(1) : (yes_4() ? std::move(k_4) : T_4(2)))) printf("T\n"); else printf("F\n"); }
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? (yes_4() ? std::move(k_4) : T_4(3)) : T_4(4))) printf("T\n"); else printf("F\n"); }
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? (yes_4() ? k_4 : T_4(5)) : T_4(6))) printf("T\n"); else printf("F\n"); }
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? (yes_4() ? T_4(7) : mk_4(8)) : T_4(9))) printf("T\n"); else printf("F\n"); }
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? (yes_4() ? [t_4 = T_4(10)](T_4 p_4) { return yes_4() ? t_4 : p_4; }(k_4) : T_4(11)) : T_4(12))) printf("T\n"); else printf("F\n"); }
  for (int i_4 = 0; i_4 < 4; i_4++) { if (bool(yes_4() ? (yes_4() ? T_4(13) : (yes_4() ? mk_4(14) : T_4(15))) : T_4(16))) printf("T\n"); else printf("F\n"); }
  return 0; }
struct T_5 { int id_5; T_5(int i_5) : id_5(i_5) { printf("+%d ", i_5); } T_5(const T_5 &o_5) : id_5(o_5.id_5 + 100) { printf("c%d ", id_5); } T_5(T_5 &&o_5) : id_5(o_5.id_5 + 200) { o_5.id_5 = 0; printf("m%d ", id_5); } ~T_5() { printf("-%d ", id_5); } T_5 &operator=(const T_5 &o_5) { id_5 = o_5.id_5; printf("=%d ", id_5); return *this; } explicit operator bool() const { printf("b%d ", id_5); return id_5 & 1; } int v_5() const { printf("v%d ", id_5); return id_5; } const T_5 &self_5() const { return *this; } };
int n_5 = 0; bool yes_5() { return (++n_5 * 7 / 3) & 1; } T_5 mk_5(int i_5) { return T_5(i_5); } int use_5(const T_5 &t_5) { return t_5.id_5; } int val_5(T_5 t_5) { return t_5.id_5; } T_5 ret_5() { return yes_5() ? (yes_5() ? T_5(30) : mk_5(31)) : T_5(32); } struct H_5 { T_5 t_5; int k_5; };
int main_5() { T_5 k_5(50);
  for (int i_5 = 0; i_5 < 4; i_5++) printf("%d\n", use_5(yes_5() ? (yes_5() ? T_5(7) : mk_5(8)) : T_5(9)));
  for (int i_5 = 0; i_5 < 4; i_5++) printf("%d\n", val_5(yes_5() ? (yes_5() ? T_5(7) : mk_5(8)) : T_5(9)));
  for (int i_5 = 0; i_5 < 4; i_5++) printf("%d\n", val_5(yes_5() ? (yes_5() ? k_5 : mk_5(8)) : T_5(9)));
  for (int i_5 = 0; i_5 < 4; i_5++) printf("%d\n", use_5((yes_5(), yes_5() ? (yes_5() ? T_5(7) : mk_5(8)) : T_5(9))));
  for (int i_5 = 0; i_5 < 4; i_5++) { const T_5 &r_5 = yes_5() ? (yes_5() ? T_5(10) : mk_5(11)) : T_5(12); printf("%d\n", r_5.id_5); }
  for (int i_5 = 0; i_5 < 4; i_5++) { T_5 r_5 = yes_5() ? (yes_5() ? T_5(13) : mk_5(14)) : T_5(15); printf("%d\n", r_5.id_5); }
  for (int i_5 = 0; i_5 < 4; i_5++) { k_5 = yes_5() ? (yes_5() ? T_5(16) : mk_5(17)) : T_5(18); printf("%d\n", k_5.id_5); }
  for (int i_5 = 0; i_5 < 4; i_5++) { (void)(yes_5() ? (yes_5() ? T_5(19) : mk_5(20)) : T_5(21)); yes_5() ? (yes_5() ? T_5(22) : mk_5(23)) : T_5(24); printf("\n"); }
  for (int i_5 = 0; i_5 < 4; i_5++) { H_5 h_5{yes_5() ? (yes_5() ? T_5(25) : mk_5(26)) : T_5(27), use_5(yes_5() ? (yes_5() ? mk_5(28) : T_5(29)) : k_5)}; printf("%d %d\n", h_5.t_5.id_5, h_5.k_5); }
  for (int i_5 = 0; i_5 < 4; i_5++) { T_5 r_5 = ret_5(); printf("%d %d\n", r_5.id_5, ret_5().v_5()); }
  for (int i_5 = 0; i_5 < 4; i_5++) { printf("%d\n", [&]() -> T_5 { return yes_5() ? (yes_5() ? k_5 : mk_5(33)) : std::move(k_5); }().id_5); }
  return 0; }
struct T_6 { int id_6; T_6(int i_6) : id_6(i_6) { printf("+%d ", i_6); } T_6(const T_6 &o_6) : id_6(o_6.id_6 + 100) { printf("c%d ", id_6); } T_6(T_6 &&o_6) : id_6(o_6.id_6 + 200) { o_6.id_6 = 0; printf("m%d ", id_6); } ~T_6() { printf("-%d ", id_6); } explicit operator bool() const { printf("b%d ", id_6); return id_6 & 1; } int v_6() const { printf("v%d ", id_6); return id_6; } };
int n_6 = 0; bool yes_6() { return (++n_6 * 7 / 3) & 1; } T_6 mk_6(int i_6) { return T_6(i_6); } const T_6 &pass_6(const T_6 &t_6) { return t_6; } int use_6(const T_6 &t_6) { return t_6.id_6; }
int main_6() {
  for (int i_6 = 0; i_6 < 4; i_6++) printf("%d\n", pass_6((yes_6() ? (use_6(T_6(1)), (yes_6() ? mk_6(2) : T_6(3))) : T_6(4))).id_6);
  for (int i_6 = 0; i_6 < 4; i_6++) printf("%d\n", pass_6((yes_6(), (yes_6() ? mk_6(5) : T_6(6)))).id_6);
  for (int i_6 = 0; i_6 < 4; i_6++) printf("%d\n", pass_6((yes_6() ? (use_6(T_6(7)), mk_6(8)) : T_6(9))).id_6);
  for (int i_6 = 0; i_6 < 4; i_6++) printf("%d\n", pass_6((yes_6() ? (use_6(T_6(10)), mk_6(11)) : mk_6(12))).id_6);
  for (int i_6 = 0; i_6 < 4; i_6++) printf("%d\n", pass_6(((89 > 2) ? (use_6(T_6(13)), (yes_6() ? mk_6(14) : ((yes_6() && bool(T_6(15))) ? (yes_6() ? mk_6(16) : T_6(17)) : T_6(18)))) : T_6(19))).id_6);
  for (int i_6 = 0; i_6 < 4; i_6++) { T_6 j_6(pass_6((yes_6() ? (use_6(T_6(20)), (yes_6() ? mk_6(21) : T_6(22))) : T_6(23))).id_6); printf("%d\n", j_6.id_6); }
  return 0; }
struct T_7 { int id_7; T_7(int i_7) : id_7(i_7) { printf("+%d ", i_7); } T_7(const T_7 &o_7) : id_7(o_7.id_7 + 100) { printf("c%d ", id_7); } ~T_7() { printf("-%d ", id_7); } explicit operator bool() const { return id_7 & 1; } };
T_7 f1_7() { return bool([t_7 = T_7(10)](int p_7) { return t_7; }(1)) ? T_7(2) : T_7(3); }
int main_7() { T_7 r_7 = f1_7(); printf("= %d\n", r_7.id_7); return 0; }
struct T_8 { int id_8; T_8(int i_8) : id_8(i_8) { printf("+%d ", i_8); } T_8(const T_8 &o_8) : id_8(o_8.id_8 + 100) { printf("c%d ", id_8); } ~T_8() { printf("-%d ", id_8); } explicit operator bool() const { return id_8 & 1; } };
T_8 f1_8() { return [t_8 = T_8(10)](int p_8) { return t_8.id_8 + p_8; }(1) == 11 ? T_8(2) : T_8(3); }
int main_8() { T_8 r_8 = f1_8(); printf("= %d\n", r_8.id_8); return 0; }
struct T_9 { int id_9; T_9(int i_9) : id_9(i_9) { printf("+%d ", i_9); } T_9(const T_9 &o_9) : id_9(o_9.id_9 + 100) { printf("c%d ", id_9); } ~T_9() { printf("-%d ", id_9); } explicit operator bool() const { return id_9 & 1; } };
T_9 f1_9(int k_9) { T_9 a_9(5); return [&a_9](int p_9) { return a_9.id_9 + p_9; }(k_9) == 11 ? a_9 : T_9(3); }
int main_9() { T_9 r_9 = f1_9(6); printf("= %d\n", r_9.id_9); T_9 q_9 = f1_9(7); return 0; }
struct T_10 { int id_10; T_10(int i_10) : id_10(i_10) { printf("+%d ", i_10); } T_10(const T_10 &o_10) : id_10(o_10.id_10 + 100) { printf("c%d ", id_10); } T_10(T_10 &&o_10) : id_10(o_10.id_10 + 200) { o_10.id_10 = 0; printf("m%d ", id_10); } ~T_10() { printf("-%d ", id_10); } explicit operator bool() const { printf("b%d ", id_10); return id_10 & 1; } int v_10() const { printf("v%d ", id_10); return id_10; } };
int n_10 = 0; bool yes_10() { return (++n_10 * 7 / 3) & 1; } T_10 mk_10(int i_10) { return T_10(i_10); }
T_10 f1_10() { T_10 t_10(1); return yes_10() ? (yes_10() ? throw T_10(2) : T_10(3)) : mk_10(4); }
T_10 f2_10() { T_10 t_10(5); return yes_10() ? (yes_10() ? (yes_10() ? throw T_10(6) : T_10(7)) : std::move(t_10)) : mk_10(8); }
T_10 f3_10() { T_10 t_10(9); return bool([t_10 = T_10(10)](T_10 p_10) { return yes_10() ? t_10 : p_10; }(std::move(t_10))) ? ((t_10.v_10() > 52) ? (yes_10() ? throw T_10(11) : T_10(12)) : std::move(t_10)) : mk_10(13); }
T_10 f4_10() { T_10 t_10(14); return yes_10() ? throw 1 : t_10; } T_10 f5_10() { T_10 t_10(15); return (yes_10(), yes_10() ? mk_10(16) : t_10); } T_10 f6_10() { return yes_10() ? (yes_10(), yes_10() ? T_10(17) : mk_10(18)) : T_10(19); }
int main_10() { T_10 (*fs_10[])() = {f1_10, f2_10, f3_10, f4_10, f5_10, f6_10}; for (auto f_10 : fs_10) for (int i_10 = 0; i_10 < 5; i_10++) { try { T_10 r_10 = f_10(); printf("= %d\n", r_10.id_10); } catch (T_10 &t_10) { printf("T%d\n", t_10.id_10); } catch (int k_10) { printf("I%d\n", k_10); } } return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); printf("7: "); printf("= %d\n", main_7()); printf("8: "); printf("= %d\n", main_8()); printf("9: "); printf("= %d\n", main_9()); printf("10: "); printf("= %d\n", main_10()); return 0; }
