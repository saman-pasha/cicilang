extern "C" int printf(const char *, ...);
 namespace ns_1 { struct bag_1 { int k_1; friend int peek_1(const bag_1 &b_1) { return b_1.k_1; } }; } int main_1() { using namespace ns_1; bag_1 a_1{1}; printf("%d\n", peek_1(a_1)); { ns_1::bag_1 b_1{2}; return peek_1(b_1); }  return 0; }
 namespace ns_2 { struct bag_2 { int k_2; friend int peek_2(const bag_2 &b_2) { return b_2.k_2; } }; } int main_2() { ns_2::bag_2 a_2{1}; printf("%d\n", peek_2(a_2)); { ns_2::bag_2 b_2{2}; return peek_2(b_2); }  return 0; }
 namespace ns_3 { struct bag_3 { int k_3; friend int peek_3(const bag_3 &b_3) { return b_3.k_3; } }; } using namespace ns_3; int main_3() { bag_3 a_3{1}; printf("%d\n", peek_3(a_3)); { ns_3::bag_3 b_3{2}; return peek_3(b_3); }  return 0; }
 namespace ns_4 { struct bag_4 { int k_4; friend int peek_4(const bag_4 &b_4) { return b_4.k_4; } }; } using ns_4::bag_4; int main_4() { bag_4 a_4{1}; printf("%d\n", peek_4(a_4)); return 0; }
 namespace ns_5 { struct bag_5 { int k_5; friend int peek_5(const bag_5 &b_5) { return b_5.k_5; } }; } typedef ns_5::bag_5 B_5; B_5 mk_5() { return B_5{5}; } int main_5() { printf("%d\n", peek_5(mk_5())); auto l_5 = [](auto x_5) { return peek_5(x_5); }; printf("%d\n", l_5(B_5{6})); return 0; }
 namespace ns_6 { struct bag_6 { int k_6; friend int peek_6(const bag_6 &b_6) { return b_6.k_6; } }; int go_6() { bag_6 b_6{7}; return peek_6(b_6); } struct Q_6 { bag_6 b_6; int f_6() { return peek_6(b_6); } }; } int main_6() { printf("%d %d\n", ns_6::go_6(), ns_6::Q_6{{8}}.f_6()); return 0; }
 namespace c_7 { struct U_7 { friend int ma_7(const U_7 &) { return 5; } }; } template <class Q_7> auto tr1_7(const Q_7 &x_7, int) -> decltype(ma_7(x_7)) { return ma_7(x_7); } template <class Q_7> int tr1_7(const Q_7 &, ...) { return -1; } int main_7() { printf("%d %d\n", tr1_7(c_7::U_7(), 0), tr1_7(1, 0)); return 0; }
 namespace c_8 { struct U_8 { friend int ma_8(const U_8 &) { return 5; } }; } template <class Q_8> concept M_8 = requires(const Q_8 &q_8) { ma_8(q_8); }; int main_8() { printf("%d %d\n", M_8<c_8::U_8>, M_8<int>); return 0; }
 namespace c_9 { struct U_9 { friend int ma_9(const U_9 &) { return 5; } }; } namespace d_9 { template <class Q_9> auto tr1_9(const Q_9 &x_9, int) -> decltype(ma_9(x_9)) { return ma_9(x_9); } template <class Q_9> int tr1_9(const Q_9 &, ...) { return -1; } } int ma_9(int); int main_9() { printf("%d %d\n", d_9::tr1_9(c_9::U_9(), 0), d_9::tr1_9(1, 0)); return 0; }
 namespace c_10 { struct U_10 { friend int ma_10(const U_10 &) { return 5; } }; struct W_10 { U_10 u_10; friend int mb_10(const W_10 &w_10) { return ma_10(w_10.u_10) + 1; } }; } template <class T_10> struct H_10 { T_10 t_10; int g_10() const { return mb_10(t_10); } friend int mc_10(const H_10 &h_10) { return mb_10(h_10.t_10) * 2; } }; int main_10() { H_10<c_10::W_10> h_10{}; printf("%d %d\n", h_10.g_10(), mc_10(h_10)); auto l_10 = [](const auto &x_10) { return ma_10(x_10); }; printf("%d\n", l_10(c_10::U_10())); return 0; }
 namespace c_11 { struct U_11 { friend int operator+(const U_11 &, int k_11) { return k_11; } friend void sw_11(U_11 &, U_11 &) { printf("sw "); } friend int sz_11(U_11 u_11, int k_11 = 3) { return k_11; } }; } int main_11() { c_11::U_11 u_11, v_11; sw_11(u_11, v_11); printf("%d %d %d\n", u_11 + 4, sz_11(u_11), sz_11(v_11, 7)); int (*p_11)(int) = [](int k_11) { return sz_11(c_11::U_11(), k_11); }; printf("%d\n", p_11(8)); return 0; }
namespace a_12 { struct S_12; template <class T_12> struct Wa_12 { T_12 t_12; }; }
namespace a_12 { namespace b_12 { struct T_12; template <class T_12> struct Wb_12 { T_12 t_12; }; } }
namespace a_12 { namespace b_12 { namespace e_12 { struct X_12; template <class T_12> struct We_12 { T_12 t_12; }; } } }
namespace c_12 { struct U_12; template <class T_12> struct Wc_12 { T_12 t_12; }; }
namespace d_12 { struct V_12; template <class T_12> struct Wd_12 { T_12 t_12; }; }
 struct G_12; template <class T_12> struct Wg_12 { T_12 t_12; }; 
namespace a_12 { struct S_12 { friend int go_12(const S_12 &, int) { return 1; } friend int po_12(const S_12 &) { return 2; } }; inline S_12 s_12; }
namespace a_12 { namespace b_12 { struct T_12 { friend int go_12(const T_12 &) { return 3; } }; inline T_12 t_12; } }
namespace c_12 { struct U_12 { friend int f_12(const U_12 &, int) { return 4; } friend int ma_12(const U_12 &) { return 5; } operator int() const { return 1; } }; inline U_12 u_12; }
 struct G_12 : ::a_12::b_12::T_12 { friend int f_12(const G_12 &) { return 6; } friend int go_12(const G_12 &, int) { return 7; } }; inline G_12 g_12; 
namespace d_12 { struct V_12 {  }; inline V_12 v_12; }
namespace a_12 { namespace b_12 { namespace e_12 { struct X_12 : ::c_12::U_12 { friend int f_12(const X_12 &, int) { return 8; } friend int h_12(const X_12 &) { return 9; } operator int() const { return 1; } }; inline X_12 x_12; } } }
template <class Q_12> auto tr1_12(const Q_12 &x_12, int) -> decltype(ma_12(x_12)) { return ma_12(x_12); }
template <class Q_12> int tr1_12(const Q_12 &, ...) { return -1; }
namespace c_12 {
inline int ka_12(::a_12::b_12::e_12::X_12, int) { return 10; }
inline int go_12(char, int) { return 11; }
}
namespace c_12 {
inline int h_12(const ::c_12::U_12 &, int) { return 12; }
}
namespace d_12 { namespace v1_12 {
inline int f_12(::d_12::V_12, int) { return 13; }
} }
namespace d_12 {
inline int po_12(::G_12, int = 0) { return 14; }
}
inline int ma_12(const ::c_12::U_12 &, int = 0) { return 19; }
namespace d_12 {
struct K4_12 {  void run_12() {
  {
  }
  printf("\n"); } };
}
namespace a_12 { namespace b_12 { namespace e_12 {
inline void run6_12() {
  printf("\n"); }
} } }
int main_12() {
  printf("%d ", ::tr1_12(::c_12::u_12, 0)); //c_12
 return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); printf("7: "); printf("= %d\n", main_7()); printf("8: "); printf("= %d\n", main_8()); printf("9: "); printf("= %d\n", main_9()); printf("10: "); printf("= %d\n", main_10()); printf("11: "); printf("= %d\n", main_11()); printf("12: "); printf("= %d\n", main_12()); return 0; }
