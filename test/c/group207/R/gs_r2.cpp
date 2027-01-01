#include <cstdio>
#include <utility>
extern "C" int printf(const char *, ...);
struct T_1 { int id_1; unsigned long me_1 = (unsigned long)this; void ck_1(const char *w_1) const { if (me_1 != (unsigned long)this) printf("!!%s%d ", w_1, id_1); } T_1(int i_1) : id_1(i_1) { printf("+%d ", i_1); } T_1(const T_1 &o_1) : id_1(o_1.id_1 + 100) { o_1.ck_1("c"); printf("c%d ", id_1); } T_1(T_1 &&o_1) : id_1(o_1.id_1 + 200) { o_1.ck_1("m"); o_1.id_1 = 0; printf("m%d ", id_1); } T_1 &operator=(const T_1 &o_1) { ck_1("="); o_1.ck_1("=o"); id_1 = o_1.id_1 + 1000; printf("=%d ", id_1); return *this; } T_1 &operator=(T_1 &&o_1) { ck_1("~"); o_1.ck_1("~o"); id_1 = o_1.id_1 + 2000; o_1.id_1 = 0; printf("~%d ", id_1); return *this; } ~T_1() { ck_1("d"); printf("-%d ", id_1); } explicit operator bool() const { ck_1("b"); return id_1 & 1; } int v_1() const { ck_1("v"); return id_1; } const T_1 &self_1() const { ck_1("s"); return *this; } };
int n_1 = 0; bool yes_1() { return (++n_1 * 7 / 3) & 1; } T_1 mk_1(int i_1) { return T_1(i_1); } T_1 mk2_1(int i_1) { T_1 t_1(i_1); if (i_1 & 1) return t_1; return T_1(i_1 + 1); } const T_1 &pass_1(const T_1 &t_1) { return t_1; } int use_1(const T_1 &t_1) { return t_1.v_1(); } int val_1(T_1 t_1) { return t_1.v_1(); } int val2_1(T_1 a_1, T_1 b_1) { return a_1.v_1() + b_1.v_1(); } struct Ag_1 { T_1 a_1; int k_1; T_1 b_1; }; struct R { T_1 xs_1[2]; }; T_1 ret_1() { return yes_1() ? (yes_1() ? T_1(30) : mk_1(31)) : T_1(32); } Ag_1 mkag_1(int i_1) { return Ag_1{T_1(i_1), 1, mk_1(i_1 + 1)}; }
#define L(...) for (int i_1 = 0; i_1 < 4; i_1++) { __VA_ARGS__; } printf("\n");
int main_1() { T_1 k_1(50);
  L(k_1 = T_1(1)) L(k_1 = mk_1(2)) L(k_1 = yes_1() ? T_1(3) : mk_1(4)) L(k_1 = yes_1() ? k_1 : T_1(5)) L(k_1 = [t_1 = T_1(6)](T_1 p_1) { return yes_1() ? t_1 : p_1; }(T_1(7))) L(k_1 = (yes_1(), T_1(8))) L(k_1 = (yes_1(), mk_1(9)))
  L(val_1(T_1(10))) L(val_1(mk_1(11))) L(val_1(yes_1() ? T_1(12) : mk_1(13))) L(val_1(yes_1() ? k_1 : mk_1(14))) L(val_1([t_1 = T_1(15)](T_1 p_1) { return yes_1() ? t_1 : p_1; }(T_1(16)))) L(val_1((yes_1(), T_1(17)))) L(val2_1(yes_1() ? (yes_1() ? T_1(18) : mk_1(19)) : T_1(20), mk2_1(21)))
  L(T_1 a_1 = mk_1(22)) L(T_1 a_1 = yes_1() ? T_1(23) : mk_1(24)) L(T_1 a_1 = yes_1() ? k_1 : mk_1(25)) L(T_1 a_1 = [t_1 = T_1(26)](T_1 p_1) { return yes_1() ? t_1 : p_1; }(T_1(27))) L(T_1 a_1 = ret_1()) L(T_1 a_1(ret_1())) L(T_1 a_1{mk_1(28)})
  L(const T_1 &a_1 = mk_1(29)) L(const T_1 &a_1 = yes_1() ? T_1(33) : mk_1(34)) L(const T_1 &a_1 = yes_1() ? k_1 : mk_1(35)) L(T_1 &&a_1 = ret_1()) L(const T_1 &a_1 = [t_1 = T_1(36)](T_1 p_1) { return yes_1() ? t_1 : p_1; }(T_1(37)))
  L(Ag_1 g_1{T_1(38), 1, mk_1(39)}) L(Ag_1 g_1 = {mk_1(40), 1, yes_1() ? T_1(41) : mk_1(42)}) L(Ag_1 g_1 = mkag_1(43)) L(const Ag_1 &g_1 = mkag_1(45)) L(const Ag_1 &g_1 = Ag_1{mk_1(47), 2, k_1}) L(mkag_1(48).a_1.v_1()) L(use_1(mkag_1(50).b_1)) L(val_1(mkag_1(52).b_1)) L(T_1 a_1 = mkag_1(54).a_1)
  L(T_1 a_1[2] = {mk_1(56), yes_1() ? T_1(57) : mk_1(58)}) L(R r_1{{mk_1(59), yes_1() ? k_1 : mk_1(60)}}) L(auto f_1 = [t_1 = mk_1(61)] { return t_1.v_1(); }; f_1()) L(auto f_1 = [k_1] { return k_1.v_1(); }; auto g_1 = f_1; g_1()) L(std::pair<T_1, int> p_1(mk_1(62), 1)) L(std::pair<T_1, int> p_1 = {T_1(63), 1}; auto q_1 = p_1)
  L(try { throw T_1(64); } catch (const T_1 &t_1) { t_1.v_1(); }) L(try { throw mk_1(65); } catch (T_1 t_1) { t_1.v_1(); }) L(try { throw yes_1() ? T_1(66) : mk_1(67); } catch (T_1 t_1) { t_1.v_1(); }) L(auto [x_1, y_1] = std::pair<T_1, T_1>(T_1(68), mk_1(69)); x_1.v_1(); y_1.v_1()) L(auto [x_1, y_1, z_1] = mkag_1(70); x_1.v_1(); z_1.v_1())
  L(if (T_1 a_1 = yes_1() ? T_1(72) : mk_1(73)) a_1.v_1()) L(T_1 *p_1 = new T_1(yes_1() ? T_1(74) : mk_1(75)); p_1->v_1(); delete p_1) L(static_cast<const T_1 &>(mk_1(76)).v_1()) L(T_1(yes_1() ? T_1(77) : mk_1(78)).v_1()) L((yes_1() ? T_1(79) : mk_1(80)).self_1().v_1()) return 0; }
static int cp_2 = 0, mk_2 = 0, dt_2 = 0; struct T_2 { int v_2; T_2(int i_2) : v_2(i_2) { mk_2++; } T_2(const T_2 &o_2) : v_2(o_2.v_2) { cp_2++; } ~T_2() { dt_2++; } int get_2() const { return v_2; } };
#define R(n_2, ...) { mk_2 = cp_2 = dt_2 = 0; int r_2 = 0; { __VA_ARGS__; } printf("%d: %d %d/%d/%d\n", n_2, r_2, mk_2, cp_2, dt_2); }
int main_2() { int a_2 = 1;
  R(1, T_2 t_2(3); auto f_2 = [c_2 = T_2([=] { return t_2.get_2(); }())] { return c_2.get_2(); }; r_2 = f_2())
  R(2, T_2 t_2(3); r_2 = [c_2 = T_2([=] { return t_2.get_2(); }())] { return c_2.get_2(); }())
  R(3, T_2 t_2(3); auto g_2 = [&] { return [c_2 = T_2([=] { return t_2.get_2(); }())] { return c_2.get_2(); }(); }; r_2 = g_2())
  R(4, T_2 t_2(3); auto g_2 = [&](int p_2) { T_2 u_2(p_2); return [c_2 = T_2([=] { return u_2.get_2(); }())] { return c_2.get_2(); }(); }; r_2 = g_2(4))
  R(5, T_2 t_2(3); auto g_2 = [&](int p_2) { return [c_2 = T_2([=] { return t_2.get_2(); }()), d_2 = T_2(p_2)] { return c_2.get_2() + d_2.get_2(); }(); }; r_2 = g_2(4))
  R(6, T_2 t_2(3); auto g_2 = [&](int p_2) { return [t_2, c_2 = T_2([=] { return t_2.get_2(); }()), d_2 = T_2(p_2)](const T_2 &x_2) { return c_2.get_2() + d_2.get_2() + x_2.get_2(); }(T_2(p_2)); }; r_2 = g_2(4))
  R(7, T_2 t_2(3); auto g_2 = [&](int p_2) { int k_2 = [c_2 = T_2([=] { return t_2.get_2(); }())] { return c_2.get_2(); }(); return k_2; }; r_2 = g_2(4))
  R(8, T_2 t_2(3); T_2 u_2([=] { return t_2.get_2(); }()); r_2 = u_2.get_2())
  R(9, T_2 t_2(3); auto g_2 = [&] { return T_2([=] { return t_2.get_2(); }()).get_2(); }; r_2 = g_2())
  R(10, T_2 t_2(3); auto g_2 = [&] { return [=] { return t_2.get_2(); }() + 1; }; r_2 = g_2())
  return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); return 0; }
