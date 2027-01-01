#include <array>
#include <coroutine>
#include <cstddef>
#include <initializer_list>
#include <iterator>
#include <type_traits>
#include <utility>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
template <class F1> auto curry1(F1 f1) {
    if constexpr (std::is_invocable_v<F1>) return f1();
    else return [f1](auto x1) { return curry1([f1, x1](auto... r1) -> decltype(f1(x1, r1...)) { return f1(x1, r1...); }); };
}
int go1() { return curry1([](int a1) { return a1 + 1; })(4) - 5; return 0; }
template <class F2> auto curry2(F2 f2) {
    if constexpr (std::is_invocable_v<F2>) return f2();
    else return [f2](auto x2) { return curry2([f2, x2](auto... r2) -> decltype(f2(x2, r2...)) { return f2(x2, r2...); }); };
}
int go2() { printf("%d\n", curry2([](int a2) { return a2 + 1; })(4)); return 0; }
template <class F3> auto curry3(F3 f3) {
    if constexpr (std::is_invocable_v<F3>) return f3();
    else return [f3](int x3) { return curry3([f3, x3](auto... r3) -> decltype(f3(x3, r3...)) { return f3(x3, r3...); }); };
}
int go3() { auto c3 = curry3([](int a3, int b3) { return a3 * 10 + b3; }); auto d3 = c3(4); printf("%d\n", d3(2)); return 0; }
template <class F4> auto run4(F4 f4) {
    if constexpr (std::is_invocable_v<F4>) return f4();
    else return run4([f4](auto... r4) -> decltype(f4(1, r4...)) { return f4(1, r4...); });
}
int go4() { printf("%d\n", run4([](int a4) { return a4 + 1; })); return 0; }
class P5 { int age_5 = 3; public:
    template <std::size_t I5> decltype(auto) get() const& { return (age_5); }
    template <std::size_t I5> decltype(auto) get() & { return (age_5); }
};
namespace std { template <> struct tuple_size<P5> : integral_constant<size_t, 1> {};
template <> struct tuple_element<0, P5> { using type = int; }; }
int go5() { P5 p5; auto& [a5] = p5; a5++; printf("%d\n", a5); return 0; }
class P6 { int age_6 = 3; public:
    template <std::size_t I6> auto& get() const& { return age_6; }
    template <std::size_t I6> auto& get() & { return age_6; }
    template <std::size_t I6> auto get() && { return std::move(age_6); }
};
int go6() { P6 p6; p6.get<0>()++; const P6& c6 = p6; printf("%d %d\n", c6.get<0>(), P6().get<0>()); return 0; }
struct Shape7 { enum class Kind7 { A7, B7 }; };
template <class D7, class B7 = Shape7> struct Cloner7 : B7 { };
struct Circle7 : Cloner7<Circle7> { Kind7 kind7() const { return Kind7::B7; } };
int go7() { return Circle7{}.kind7() == Shape7::Kind7::B7 ? 0 : 1; }
struct F8 { int d8; F8(int c8) : d8(c8) {} };
int f8(std::initializer_list<F8> v8) { return v8.begin()->d8; }
int go8() { return f8({F8(1)}) - 1; }
struct F9 { int d9; F9(int c9, int e9) : d9(c9 + e9) {} };
int f9(std::initializer_list<F9> v9) { return v9.begin()->d9; }
int go9() { return f9({F9(1, 2)}) - 3; }
struct B10 { int n10; explicit B10(int a10, int b10) : n10(0) {} B10(std::initializer_list<int> l10) : n10(l10.size() + 5) {} };
int go10() { B10 c10 = {5, 6}; return c10.n10 - 7; }
struct V11 { int n11 = 0; constexpr V11(std::initializer_list<int> l11) { for (int v11 : l11) n11 += v11; } };
constexpr V11 a11 = {1, 2};
enum { N11 = a11.n11 }; int arr11[a11.n11];
int go11() { return sizeof arr11 / sizeof *arr11 - 3 + N11 - 3; }
struct F12 { int d12; F12(int c12) : d12(c12) {} };
int f12(std::initializer_list<F12> v12) { return v12.begin()->d12; }
int go12() { F12 a12(1); return f12({a12}) - 1; }
struct F13 { int d13; F13(int c13) : d13(c13) {} };
int go13() { std::initializer_list<F13> v13 = {F13(1)}; return v13.begin()->d13 - 1; }
struct F14 { int d14; F14(int c14) : d14(c14) {} };
int f14(std::initializer_list<F14> v14) { return v14.begin()->d14; }
int go14() { return f14({1, 2}) - 1; }
struct F15 { int d15; F15(int c15) : d15(c15) {} };
int f15(std::initializer_list<F15> v15) { return v15.begin()->d15; }
int go15() { return f15({F15{1}, F15{2}}) - 1; }
struct F16 { int d16; F16(int c16) : d16(c16) {} };
int f16(std::initializer_list<F16> v16) { return v16.begin()->d16; }
int go16() { return f16({F16(1), F16(2)}) - 1; }
struct F17 { int d17; F17(int c17) : d17(c17) {} };
struct W17 { int d17; W17(std::initializer_list<F17> v17) : d17(v17.begin()->d17) {} };
int go17() { W17 w17{F17(1), F17(2)}; W17 u17({F17(1)}); return w17.d17 - 1 + u17.d17 - 1; }
struct B18 { int n18; explicit B18(int a18, int b18) : n18(0) {} B18(std::initializer_list<int> l18) : n18(l18.size() + 5) {} };
B18 mk18() { return {1, 2, 3}; }
int go18() { B18 c18 = {5, 6}; B18 d18{5, 6}; B18 e18(5, 6); return c18.n18 - 7 + d18.n18 - 7 + e18.n18 + mk18().n18 - 8; }
struct V19 { int k19; V19(std::initializer_list<int> l19) : k19(1) {} V19(std::initializer_list<const char *> l19) : k19(2) {} };
int go19() { V19 a19{1, 2}; V19 b19{"x", "y"}; V19 c19 = {"z"}; return a19.k19 - 1 + b19.k19 - 2 + c19.k19 - 2; }
struct V20 { int k20; V20(std::initializer_list<int> l20) : k20(1) {} V20(std::initializer_list<double> l20) : k20(2) {} V20(std::initializer_list<long> l20) : k20(3) {} };
int go20() { V20 a20{1, 2}; V20 b20{1.5, 2.5}; V20 c20 = {3l, 4l}; short s20 = 1; V20 d20{s20, s20}; return a20.k20 - 1 + b20.k20 - 2 + c20.k20 - 3 + d20.k20 - 1; }
struct V21 { int n21 = 0; constexpr V21(std::initializer_list<int> l21) { for (int v21 : l21) n21 += v21; } };
constexpr V21 a21 = {1, 2}; static_assert(a21.n21 == 3); int go21() { return a21.n21 - 3; }
struct V22 { int n22 = 0; constexpr V22(std::initializer_list<int> l22) { for (int v22 : l22) n22 += v22; } };
constexpr V22 a22{1, 2}; static_assert(a22.n22 == 3); int go22() { return a22.n22 - 3; }
struct V23 { int n23 = 0; constexpr V23(std::initializer_list<int> l23) { for (int v23 : l23) n23 += v23; } };
static_assert(V23{1, 2}.n23 == 3); static_assert(V23({1, 2}).n23 == 3); int go23() { return 0; }
struct V24 { int n24 = 0; constexpr V24(std::initializer_list<int> l24) : n24((int)l24.size()) { } };
constexpr V24 a24 = {1, 2}; static_assert(a24.n24 == 2); int go24() { return a24.n24 - 2; }
struct V25 { int n25 = 0; constexpr V25(std::initializer_list<int> l25) { for (const int *p25 = l25.begin(); p25 != l25.end(); ++p25) n25 += *p25; } };
constexpr V25 a25 = {1, 2}; static_assert(a25.n25 == 3); int go25() { return a25.n25 - 3; }
constexpr int f26(std::initializer_list<int> l26) { int n26 = 0; for (int v26 : l26) n26 += v26; return n26; }
static_assert(f26({1, 2}) == 3); constexpr int k26 = f26({1, 2, 3}); int go26() { return k26 - 6; }
struct L27 { int k27; constexpr L27(int i27) : k27(i27) {} constexpr L27(std::initializer_list<int> l27) : k27(100) { for (int v27 : l27) k27 += v27; } };
L27 g27 = {5}; const L27 &r27 = {6}; constexpr L27 c27{7}; L27 d27(8); const L27 ar27[2] = {{1, 2}, {3}}; struct W27 { L27 a27; int b27; }; W27 w27{{1, 2, 3}, 4}; constexpr W27 cw27 = {{4, 5}, 6}; static_assert(cw27.a27.k27 == 109);
int go27() { printf("%d %d %d %d %d %d %d %d\n", g27.k27, r27.k27, c27.k27, d27.k27, ar27[0].k27, ar27[1].k27, w27.a27.k27, cw27.a27.k27); return 0; }
struct L28 { int k28; L28(std::initializer_list<int> l28) : k28(100) { for (int v28 : l28) k28 += v28; puts("made"); } };
L28 g28 = {5}; static L28 s28{1, 2}; int go28() { puts("main"); printf("%d %d\n", g28.k28, s28.k28); return 0; }
struct B29 { std::size_t n29; B29() : B29(0) {} explicit B29(std::size_t n29, int v29 = 0) : n29(n29) {} B29(std::initializer_list<int> l29) : B29(l29.size() + 5) {}
 B29(const B29&) = default; B29& operator=(B29 o29) { n29 = o29.n29; return *this; } };
int go29() { B29 c29; c29 = {5, 6}; return c29.n29 == 7 ? 0 : 1; }
struct B30 { int n30; B30() : n30(0) {} B30(std::initializer_list<int> l30) : n30(l30.size() + 5) {} B30(const B30&) = default; B30& operator=(B30 o30) { n30 = o30.n30; return *this; } };
int go30() { B30 c30; c30 = {5, 6}; return c30.n30 == 7 ? 0 : 1; }
struct B31 { int n31; B31() : n31(0) {} B31(std::initializer_list<int> l31) : n31(l31.size() + 5) {} B31(const B31&) = default; B31& operator=(const B31 &o31) { n31 = o31.n31; return *this; } };
int go31() { B31 c31; c31 = {5, 6}; return c31.n31 == 7 ? 0 : 1; }
struct B32 { int n32; B32() : n32(0) {} B32(int a32, int b32) : n32(a32 + b32) {} B32(const B32&) = default; B32& operator=(B32 o32) { n32 = o32.n32; return *this; } };
int go32() { B32 c32; c32 = {5, 6}; B32 d32; d32 = B32{1, 2}; return c32.n32 == 11 ? 0 : 1; }
struct B33 { int n33; B33() : n33(0) {} B33(int a33, int b33) : n33(a33 + b33) {} };
int go33() { B33 c33; c33 = {5, 6}; return c33.n33 == 11 ? 0 : 1; }
struct B34 { int n34; B34() : n34(0) {} explicit B34(int a34, int b34) : n34(a34 + b34) {} B34(std::initializer_list<int> l34) : n34(l34.size() + 5) {} };
int go34() { B34 c34; c34 = {5, 6}; return c34.n34 == 7 ? 0 : 1; }
struct B35 { int n35; B35() : n35(0) {} B35(std::initializer_list<int> l35) : n35(l35.size() + 5) {} B35& operator=(std::initializer_list<int> l35) { n35 = l35.size() + 50; return *this; } };
int go35() { B35 c35; c35 = {5, 6}; return c35.n35 == 52 ? 0 : 1; }
struct M36 { std::array<std::pair<char, int>, 2> e36; constexpr int at36(char k36) const { for (const auto& p36 : e36) if (p36.first == k36) return p36.second; return -1; } };
int go36() { constexpr M36 m36{std::pair{'a', 1}, std::pair{'b', 2}}; static_assert(m36.at36('b') == 2); printf("%d\n", m36.at36('a')); return 0; }
template <class K37, int N37> struct M37 { std::array<std::pair<K37, int>, N37> e37; constexpr int at37(int k37) const { return e37[k37].second; } };
template <class K37, class... R37> M37(std::pair<K37, int>, R37...) -> M37<K37, 1 + sizeof...(R37)>;
int go37() { constexpr M37 m37{std::pair{'a', 1}, std::pair{'b', 2}}; static_assert(m37.at37(1) == 2); printf("%d\n", m37.at37(0)); return 0; }
int go38() { constexpr std::array<std::pair<char, int>, 2> e38{std::pair{'a', 1}, std::pair{'b', 2}}; static_assert(e38[1].second == 2); printf("%d\n", e38[0].second); return 0; }
struct V39 { int n39 = 0; constexpr V39(std::initializer_list<int> l39) { for (int v39 : l39) n39 += v39; } };
constexpr V39 a39({1, 2});
static_assert(a39.n39 == 3);
static_assert(V39{1, 2}.n39 == 3);
int go39() { return 0; }
struct A40 { double r40; };
struct B40 { double w40, h40; };
template <class T40> struct W40 { A40 a40; template <class U40, class = decltype(static_cast<T40 (*)(T40)>(nullptr)({static_cast<U40 &&>(*static_cast<U40 *>(nullptr))}))> W40(U40 &&) {} };
int go40() { return std::is_constructible_v<W40<A40>, B40> + 2 * std::is_constructible_v<W40<A40>, A40>; }
struct A41 { double r41; };
struct B41 { double w41, h41; };
template <class T41, class U41, class = void> struct ok41 { static constexpr int v41 = 0; };
template <class T41, class U41> struct ok41<T41, U41, decltype(void(new T41[1]{static_cast<U41 &&>(*(U41 *)nullptr)}))> { static constexpr int v41 = 1; };
template <class U41> U41 &&dv41();
template <class T41> struct Arr41 { T41 t41[1]; };
template <class T41, class U41, class = void> struct ok2_41 { static constexpr int v41 = 0; };
template <class T41, class U41> struct ok2_41<T41, U41, decltype(void(Arr41<T41>{{dv41<U41>()}}))> { static constexpr int v41 = 1; };
int go41() { return ok2_41<A41, B41>::v41 + 2 * ok2_41<B41, B41>::v41 + 4 * ok2_41<A41, A41>::v41 + 8 * ok2_41<A41, B41 &>::v41; }
template <class U42> U42 &&dv42();
template <class T42> struct Arr42 { T42 t42[1]; };
template <class T42, class U42, class = void> struct ok42 { static constexpr int v42 = 0; };
template <class T42, class U42> struct ok42<T42, U42, decltype(void(Arr42<T42>{{dv42<U42>()}}))> { static constexpr int v42 = 1; };
int go42() { return ok42<int, double>::v42 + 2 * ok42<int, char>::v42 + 4 * ok42<int *, int>::v42; }
struct A43 { double r43; };
struct B43 { double w43, h43; };
template <class T43> struct W43 { template <class U43, class = decltype(static_cast<T43 (*)(T43)>(nullptr)({static_cast<U43 &&>(*static_cast<U43 *>(nullptr))}))> W43(U43 &&) {} };
int go43() { return std::is_constructible_v<W43<A43>, B43> + 2 * std::is_constructible_v<W43<A43>, A43>; }
template <class T44> struct P44 { T44 v44; template <class U44> friend P44<std::pair<T44, U44>> operator&(P44 a44, P44<U44> b44) { return {{a44.v44, b44.v44}}; } };
int go44() { P44<int> p44{3}; return (p44 & p44).v44.second - 3; }
struct C45 { int k45; }; struct F45 { int operator()(const C45&) const { return 1; } template <class T45> int operator()(T45&&) const { return 2; } };
template <class G45, class... A45> int inv45(G45 &&g45, A45 &&...a45) { return __builtin_invoke(std::forward<G45>(g45), std::forward<A45>(a45)...); }
template <class G45, class... A45> int inv2_45(G45 &&g45, A45 &&...a45) { return std::forward<G45>(g45)(std::forward<A45>(a45)...); }
int go45() { C45 s45{1}; const C45 c45{2}; printf("%d%d%d %d%d%d %d%d%d\n", inv45(F45{}, C45{}), inv45(F45{}, s45), inv45(F45{}, c45), inv2_45(F45{}, C45{}), inv2_45(F45{}, s45), inv2_45(F45{}, c45), F45{}(C45{}), F45{}(s45), F45{}(c45)); return 0; }
struct A46 { int v46; };
int go46() { auto fn46 = [](A46 *a46, int k46) { return a46 == NULL ? k46 : 0; }; return fn46(NULL, 9) - 9; }
struct A47 { int v47; }; int f47(A47 *a47, int k47) { return a47 == NULL ? k47 : 0; }
int go47() { return f47(NULL, 9) - 9; }
struct A48 { int v48; }; template <class F48> int call48(F48 f48) { A48 *p48 = nullptr; return f48(p48, 9); }
int go48() { return call48([](A48 *a48, int k48) { return a48 == NULL ? k48 : 0; }) - 9; return 0; }
struct A49 { int v49; }; template <class R49, class... As49> struct Fn49 { R49 (*inv49)(void *, As49...); void *o49; template <class F49> static R49 run49(void *p49, As49... a49) { return (*(F49 *)p49)(std::forward<As49>(a49)...); } template <class F49> Fn49(F49 &f49) : inv49(&run49<F49>), o49(&f49) {} R49 operator()(As49... a49) const { return inv49(o49, std::forward<As49>(a49)...); } };
int go49() { auto l49 = [](A49 *a49, int k49) { return a49 == NULL ? k49 : 0; }; Fn49<int, A49 *, int> f49(l49); return f49(NULL, 9) - 9; }
template <class T50, class = void> struct eqz50 : std::false_type {}; template <class T50> struct eqz50<T50, std::void_t<decltype(std::declval<T50>() == 0L)>> : std::true_type {}; template <class T50, class = void> struct eqo50 : std::false_type {}; template <class T50> struct eqo50<T50, std::void_t<decltype(std::declval<T50>() == 1)>> : std::true_type {};
template <class T50, class = void> struct eqn50 : std::false_type {}; template <class T50> struct eqn50<T50, std::void_t<decltype(std::declval<T50>() == NULL)>> : std::true_type {};
int go50() { return eqz50<int *>::value + eqo50<int *>::value * 2 + eqn50<int *>::value * 4 + eqz50<int>::value * 8 + eqo50<double>::value * 16 - 29; }
struct G51 { struct promise_type { int v51; int w51 = 7; G51 get_return_object() { return {std::coroutine_handle<promise_type>::from_promise(*this)}; } std::suspend_always initial_suspend() { return {}; } std::suspend_always final_suspend() noexcept { return {}; } void return_void() {} void unhandled_exception() {} }; std::coroutine_handle<promise_type> h51; };
G51 g51(int k51) { co_return; } G51 g2_51(int k51, short m51) { co_return; } G51 g3_51(const char *p51) { co_return; } G51 g4_51(int a51, int b51, int c51) { co_return; }
int go51() { G51 x51 = g51(5); G51 y51 = g2_51(6, 8); G51 z51 = g3_51("x"); G51 u51 = g4_51(1, 2, 3); printf("%d %d %d %d\n", x51.h51.promise().v51, x51.h51.promise().w51, y51.h51.promise().v51, y51.h51.promise().w51); x51.h51.destroy(); y51.h51.destroy(); z51.h51.destroy(); u51.h51.destroy(); return 0; }
struct M52 { int k52; M52(int x52) : k52(x52) {} M52(const M52 &o52) : k52(o52.k52) { printf("cc "); } M52(M52 &&o52) : k52(o52.k52) { printf("mc "); } M52 &operator=(const M52 &o52) { k52 = o52.k52; printf("ca "); return *this; } M52 &operator=(M52 &&o52) { k52 = o52.k52; printf("ma "); return *this; } };
struct A52 { M52 m52; A52(int x52) : m52(x52) {} A52(const A52 &o52) : m52(o52.m52) { printf("Acc "); } A52(A52 &&) = default; A52 &operator=(const A52 &o52) { m52 = o52.m52; printf("Aca "); return *this; } A52 &operator=(A52 &&) = default; };
struct B52 { M52 m52; B52(int x52) : m52(x52) {} B52(B52 &&o52) : m52(std::move(o52.m52)) { printf("Bmc "); } B52(const B52 &) = default; B52 &operator=(B52 &&o52) { m52 = std::move(o52.m52); printf("Bma "); return *this; } B52 &operator=(const B52 &) = default; };
struct C52 : A52 { using A52::A52; using A52::operator=; C52(const C52 &) = default; C52(C52 &&) = default; C52 &operator=(const C52 &) = default; C52 &operator=(C52 &&) = default; }; struct D52 { A52 a52; B52 b52; D52(int x52) : a52(x52), b52(x52) {} };
template <class T52> void t52(const char *n52) { printf("%s: ", n52); T52 x52(1), y52(2); x52 = y52; printf("| "); x52 = std::move(y52); printf("| "); T52 z52 = x52; printf("| "); T52 w52 = std::move(x52); printf("| "); x52 = T52(5); printf("\n"); }
int go52() { t52<A52>("A"); t52<B52>("B"); t52<C52>("C"); t52<D52>("D"); return 0; }
struct A53 { int m53; A53(int x53) : m53(x53) {} A53(const A53 &o53) : m53(o53.m53) { printf("Acc "); } A53(A53 &&) = default; A53 &operator=(const A53 &o53) { m53 = o53.m53; printf("Aca "); return *this; } A53 &operator=(A53 &&) = default; }; struct A2_53 { int m53; A2_53(int x53) : m53(x53) {} A2_53(const A2_53 &o53) : m53(o53.m53) { printf("Acc "); } A2_53 &operator=(const A2_53 &o53) { m53 = o53.m53; printf("Aca "); return *this; } ~A2_53() {} };
template <class T53> void t53(const char *n53) { printf("%s: ", n53); T53 x53(1), y53(2); x53 = y53; printf("| "); x53 = std::move(y53); printf("| "); T53 z53 = x53; printf("| "); T53 w53 = std::move(x53); printf("| "); x53 = T53(5); printf("\n"); }
int go53() { t53<A53>("A"); t53<A2_53>("A2"); A53 a53(1), b53(2); a53 = std::move(b53); A53 c53 = std::move(a53); A53 *p53 = new A53(std::move(c53)); *p53 = A53(4); printf("%d\n", p53->m53); delete p53; return 0; }
template <std::size_t N54> struct fs54 { char s54[N54]; constexpr fs54(const char (&a54)[N54]) { for (std::size_t i54 = 0; i54 < N54; ++i54) s54[i54] = a54[i54]; } constexpr std::size_t size() const { return N54 - 1; } }; template <fs54 S54> struct Lit54 { static constexpr auto n54 = S54.size(); int v54 = 0; };
namespace ns54 { template <fs54 S54> struct L2_54 { int v54; }; } template <fs54 S54> constexpr auto operator""_f54() { return Lit54<S54>{}; }
int go54() { auto a54 = Lit54<"abc">{4}; auto b54 = ns54::L2_54<"q">{5}; auto c54 = "hello"_f54; return a54.n54 - 3 + a54.v54 - 4 + b54.v54 - 5 + c54.n54 - 5 + ns54::L2_54<"q">{5}.v54 - 5; }
template <class T55> constexpr auto lut55 = [] { std::array<T55, 4> a55{}; T55 v55 = 1; for (auto& x55 : a55) { x55 = v55; v55 *= 2; } return a55; }();
int go55() { printf("%d %g\n", lut55<int>[3], lut55<double>[2]); return 0; }
template <class K56, class V56, std::size_t N56> struct Map56 { std::array<std::pair<K56, V56>, N56> d56; constexpr Map56(std::array<std::pair<K56, V56>, N56> x56) : d56(x56) {} constexpr V56 at56(K56 k56) const { for (auto &p56 : d56) if (p56.first == k56) return p56.second; return V56{}; } };
constexpr Map56<char, int, 2> m56({{{'a', 1}, {'b', 2}}}); static_assert(m56.at56('b') == 2); int go56() { return 0; }
struct S57 { int v57; friend int size(const S57& p57) { return p57.v57; } };
int go57() { S57 s57{3}; auto x57 = size(s57); static_assert(__is_same(decltype(size(s57)), int)); return x57 - 3; }
struct S58 { int v58; friend int size(const S58& p58) { return p58.v58; } };
template <class T58> auto f58(const T58 &t58) { return size(t58); } template <class T58> concept C58 = requires(T58 t58) { { size(t58) } -> std::same_as<int>; }; static_assert(C58<S58>);
int go58() { S58 s58{3}; return f58(s58) - 3; }
namespace g59 { struct S59 { int v59; friend int size(const S59& p59) { return p59.v59; } }; }
int go59() { g59::S59 s59{3}; auto x59 = size(s59); static_assert(__is_same(decltype(size(s59)), int)); return x59 - 3; }
namespace g60 { struct S60 { int v60; }; int size(const S60& p60) { return p60.v60; } }
int go60() { g60::S60 s60{3}; auto x60 = size(s60); static_assert(__is_same(decltype(size(s60)), int)); return x60 - 3; }
struct S61 { int v61; }; int size(const S61& p61) { return p61.v61; }
int go61() { S61 s61{3}; auto x61 = size(s61); static_assert(__is_same(decltype(size(s61)), int)); return x61 - 3 + (int)std::size("ab") - 3; }
struct S62 { int v62; friend int size(const S62& p62) { return p62.v62; } }; int size(const S62 &);
int go62() { S62 s62{3}; auto x62 = size(s62); static_assert(__is_same(decltype(size(s62)), int)); return x62 - 3 + (int)std::size("ab") - 3; }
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
  printf(" = %d\n", go20());
  printf(" = %d\n", go21());
  printf(" = %d\n", go22());
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
  printf(" = %d\n", go27());
  printf(" = %d\n", go28());
  printf(" = %d\n", go29());
  printf(" = %d\n", go30());
  printf(" = %d\n", go31());
  printf(" = %d\n", go32());
  printf(" = %d\n", go33());
  printf(" = %d\n", go34());
  printf(" = %d\n", go35());
  printf(" = %d\n", go36());
  printf(" = %d\n", go37());
  printf(" = %d\n", go38());
  printf(" = %d\n", go39());
  printf(" = %d\n", go40());
  printf(" = %d\n", go41());
  printf(" = %d\n", go42());
  printf(" = %d\n", go43());
  printf(" = %d\n", go44());
  printf(" = %d\n", go45());
  printf(" = %d\n", go46());
  printf(" = %d\n", go47());
  printf(" = %d\n", go48());
  printf(" = %d\n", go49());
  printf(" = %d\n", go50());
  printf(" = %d\n", go51());
  printf(" = %d\n", go52());
  printf(" = %d\n", go53());
  printf(" = %d\n", go54());
  printf(" = %d\n", go55());
  printf(" = %d\n", go56());
  printf(" = %d\n", go57());
  printf(" = %d\n", go58());
  printf(" = %d\n", go59());
  printf(" = %d\n", go60());
  printf(" = %d\n", go61());
  printf(" = %d\n", go62());
}
