#include <concepts>
#include <iterator>
#include <map>
#include <memory>
#include <ranges>
#include <span>
#include <string>
#include <type_traits>
#include <utility>
#include <variant>
#include <vector>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
struct P1 { int v1; friend void swap(P1& a1, P1& b1) noexcept { puts("mine"); int t1 = a1.v1; a1.v1 = b1.v1; b1.v1 = t1; } };
int go1() { P1 a1{1}, b1{2}; std::ranges::swap(a1, b1); printf("%d\n", a1.v1); return 0; }
namespace g2 { struct P2 { int v2; }; void swap(P2& a2, P2& b2) noexcept { puts("mine"); int t2 = a2.v2; a2.v2 = b2.v2; b2.v2 = t2; } }
int go2() { g2::P2 a2{1}, b2{2}; std::ranges::swap(a2, b2); printf("%d\n", a2.v2); return 0; }
namespace z3 { template <class T3> void swap(T3 &, T3 &) = delete; template <class T3> concept sw3 = requires(T3 &a3, T3 &b3) { swap(a3, b3); }; template <class T3> void doit3(T3 &a3, T3 &b3) { if constexpr (sw3<T3>) swap(a3, b3); else puts("none"); } }
namespace g3 { struct P3 { int v3; friend void swap(P3& a3, P3& b3) noexcept { puts("mine"); int t3 = a3.v3; a3.v3 = b3.v3; b3.v3 = t3; } }; }
int go3() { g3::P3 a3{1}, b3{2}; z3::doit3(a3, b3); int x3 = 1, y3 = 2; z3::doit3(x3, y3); printf("%d\n", a3.v3); return 0; }
namespace g4 { struct S4 { int v4; friend int size(const S4& p4) { return p4.v4; } friend const int *data(const S4 &s4) { return &s4.v4; } }; }
int go4() { g4::S4 s4{3}; printf("%d\n", (int)size(s4)); printf("%d\n", (int)std::ranges::size(s4)); return 0; }
struct S5 { int v5; friend int size(const S5& p5) { return p5.v5; } };
int go5() { S5 s5{3}; return std::ranges::size(s5) - 3; }
struct R6 { int a6[3]; friend int *begin(R6 &r6) { return r6.a6; } friend int *end(R6 &r6) { return r6.a6 + 3; } friend const int *begin(const R6 &r6) { return r6.a6; } friend const int *end(const R6 &r6) { return r6.a6 + 3; } };
int go6() { R6 r6{{1, 2, 3}}; int s6 = 0; for (auto p6 = std::ranges::begin(r6); p6 != std::ranges::end(r6); ++p6) s6 += *p6; printf("%d %d\n", s6, (int)std::ranges::size(r6)); static_assert(std::ranges::range<R6>); for (int x6 : r6) s6 += x6; printf("%d\n", s6); return 0; }
int f7(std::span<const int> s7) { return (int)s7.size(); } struct Q7 { std::span<const int> s7; }; std::span<const int> g7(int (&a7)[2]) { return a7; }
int go7() { int c7[2]{1, 1}; Q7 q7{c7}; static_assert(std::is_convertible_v<int (&)[2], std::span<const int>>); static_assert(std::is_convertible_v<int (&)[2], std::span<int>>); static_assert(!std::is_convertible_v<const int (&)[2], std::span<int>>); return f7(c7) - 2 + (int)q7.s7.size() - 2 + (int)g7(c7).size() - 2; }
template <class T8> int cnt8(std::span<const T8> s8) { return (int)s8.size(); }
int go8() { int c8[2]{1, 1}; return cnt8<int>(c8) - 2; }
template <class T9> int cnt9(std::span<const T9> s9) { return (int)s9.size(); }
int go9() { std::vector<int> c9{1, 1}; return cnt9<int>(c9) - 2; }
template <std::size_t N10> int sum10(std::span<const int, N10> s10) { return (int)s10.size(); }
int go10() { int c10[2]{1, 1}; return sum10<std::dynamic_extent>(c10) - 2; }
template <std::size_t N11> int sum11(std::span<const int, N11> s11) { return (int)s11.size(); }
int go11() { std::vector<int> c11{1, 1}; return sum11<std::dynamic_extent>(c11) - 2; }
template <class T12> struct Node12 { T12 val12; std::vector<Node12> kids12; };
int go12() { Node12<int> t12; t12.kids12.push_back({}); return t12.kids12.size() - 1; }
template <class T13> struct Node13 { T13 val13; std::vector<Node13> kids13; };
int go13() { Node13<int> t13{1, {}}; return t13.kids13.size(); }
template <class T14> struct Node14 { T14 val14; std::vector<Node14<T14>> kids14; };
int go14() { Node14<int> t14{1, {}}; Node14<int> u14 = {1, {t14, {2, {}}}}; return u14.kids14.size() - 2; }
struct Node15 { int val15; std::vector<Node15> kids15; };
int go15() { Node15 t15{1, {}}; Node15 u15 = {1, {t15, {2, {}}}}; return u15.kids15.size() - 2; }
template <class T16> struct Node16 { T16 val16; std::vector<std::unique_ptr<Node16>> kids16; Node16 *up16 = nullptr; };
int go16() { Node16<int> t16{1, {}}; t16.kids16.push_back(std::make_unique<Node16<int>>(Node16<int>{2, {}, &t16})); return t16.kids16[0]->val16 - 2 + t16.kids16[0]->up16->val16 - 1; }
template <class T17> struct Trie17 { std::map<char, Trie17> next17; T17 v17{}; bool end = false; void add17(const std::string &s17, T17 x17) { Trie17 *t17 = this; for (char c17 : s17) t17 = &t17->next17[c17]; t17->v17 = x17; t17->end = true; } const T17 *find(const std::string &s17) const { const Trie17 *t17 = this; for (char c17 : s17) { auto it17 = t17->next17.find(c17); if (it17 == t17->next17.end()) return nullptr; t17 = &it17->second; } return t17->end ? &t17->v17 : nullptr; } };
int go17() { Trie17<int> t17; t17.add17("ab", 5); t17.add17("ac", 6); return *t17.find("ab") - 5 + (t17.find("x") == nullptr ? 0 : 1); }
struct W18 { int k18 = 4; }; int go18() { const std::variant<int> v18; const std::variant<W18, int> w18; printf("%d %d\n", std::get<0>(v18), std::get<0>(w18).k18); return 0; }
struct It19 { int i19 = 0; }; template <class T19> concept A19 = requires { ::new T19; }; template <A19 I19> struct R19 { I19 b19; };
struct M19 { R19<It19> all19() { return {It19{1}}; } }; int go19() { M19 m19; return m19.all19().b19.i19 - 1; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
}
