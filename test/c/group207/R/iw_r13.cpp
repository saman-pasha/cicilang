#include <string>
#include <utility>
#include <vector>
extern "C" int printf(const char *, ...);
template <class T1> struct P1 { T1 v1; P1<std::vector<T1>> many1() const { return {{v1}}; }
 template <class U1> friend P1<std::pair<T1, U1>> operator&(P1 a1, P1<U1> b1) { return {{a1.v1, b1.v1}}; } };
int go1() { P1<int> p1{3}; printf("%d\n", (p1 & p1).v1.second); return 0; }
template <class T2> struct P2 { T2 v2; template <class U2> friend P2<std::vector<U2>> two2(P2 a2, P2<U2> b2) { return {{b2.v2, b2.v2}}; } };
int go2() { P2<int> p2{3}; return two2(p2, p2).v2.size() - 2; }
template <class T3> struct P3 { T3 v3; }; template <class T3, class U3> P3<std::vector<U3>> two3(P3<T3> a3, P3<U3> b3) { return {{b3.v3, b3.v3}}; }
int go3() { P3<int> p3{3}; return two3(p3, p3).v3.size() - 2; }
template <class T4> struct P4 { T4 v4; template <class U4> friend P4<std::pair<T4, U4>> op4(P4 a4, P4<U4> b4) { return {{a4.v4, b4.v4}}; } };
int go4() { P4<int> p4{3}; std::vector<int> q4{1}; return op4(p4, p4).v4.second - 3 + q4.size() - 1; }
template <class T5> struct P5 { T5 v5; std::vector<T5> w5() const { return {v5}; } template <class U5> friend P5<std::pair<T5, U5>> op5(P5 a5, P5<U5> b5) { return {{a5.v5, b5.v5}}; } };
int go5() { P5<int> p5{3}; return op5(p5, p5).v5.second - 3; }
template <class T6> struct P6 { T6 v6; P6<std::vector<T6>> many6() const { return {{v6}}; } template <class U6> friend P6<U6> op6(P6 a6, P6<U6> b6) { return b6; } };
int go6() { P6<int> p6{3}; return op6(p6, p6).v6 - 3; }
template <class T7> struct P7 { T7 v7; P7<std::vector<T7>> many7() const; template <class U7> friend P7<U7> op7(P7 a7, P7<U7> b7) { return b7; } };
int go7() { P7<int> p7{3}; return op7(p7, p7).v7 - 3; }
struct Q8 { int k8; template <class F8> Q8(F8 f8) : k8(f8(1)[0]) {} }; struct P8 { Q8 run8; int z8() const { return 3; } P8 many8() const { return {[r8 = z8()](int s8) { return std::vector<int>(s8, r8); }}; } };
int go8() { P8 p8{[](int x8) { return std::vector<int>(x8, 4); }}; return p8.many8().run8.k8 - 3; }
struct Q9 { int k9; template <class F9> Q9(F9 f9) : k9(f9(1)[0]) {} }; struct P9 { Q9 run9; int z9() const { return 3; } P9 many9() const { return P9{[r9 = z9()](int s9) { return std::vector<int>(s9, r9); }}; } };
int go9() { P9 p9{[](int x9) { return std::vector<int>(x9, 4); }}; return p9.many9().run9.k9 - 3; }
template <class T10> struct P10 { T10 v10; P10<std::vector<T10>> many10() const { return {{v10}}; } template <class U10> friend P10<std::pair<T10, U10>> op10(P10 a10, P10<U10> b10) { return {{a10.v10, b10.v10}}; } };
int go10() { P10<int> p10{3}; return op10(p10, p10).v10.second - 3; }
template <class T11> struct P11 { T11 v11; P11<std::vector<T11>> many11() const { return {{v11}}; } template <class U11> friend P11<std::pair<T11, U11>> op11(P11 a11, P11<U11> b11); };
template <class T11, class U11> P11<std::pair<T11, U11>> op11(P11<T11> a11, P11<U11> b11) { return {{a11.v11, b11.v11}}; } int go11() { P11<int> p11{3}; return p11.v11 - 3; }
template <class T12> struct P12 { T12 v12; P12<std::vector<T12>> many12() const { return {{v12}}; }
 template <class U12> friend P12<std::pair<T12, U12>> operator&(P12 a12, P12<U12> b12) { return {{a12.v12, b12.v12}}; } };
int go12() { P12<int> p12{3}; printf("%d\n", (p12 & p12).v12.second); return 0; }
int go13() { auto add13 = [](auto a13) { return [a13](auto b13) { return [a13, b13](auto c13) { return a13 + b13 + c13; }; }; }; std::string s13 = add13(std::string("a"))("b")("c"); printf("%s\n", s13.c_str()); return 0; }
int go14() { auto add14 = [](std::string a14) { return [a14](const char *b14) { return a14 + b14; }; }; std::string s14 = add14("a")("b"); printf("%s\n", s14.c_str()); return 0; }
int go15() { auto add15 = [](std::string a15) { return [a15](const char *b15) { return [a15, b15](const char *c15) { return a15 + b15 + c15; }; }; }; std::string s15 = add15("a")("b")("c"); printf("%s\n", s15.c_str()); return 0; }
int go16() { auto wrap16 = [](auto a16) { return [=](auto... b16) { return (a16 + ... + b16); }; }; std::string s16 = wrap16(std::string("x"))("y", "z"); printf("%s\n", s16.c_str()); const char *q16 = [](const char *p16) { return [p16] { return p16; }; }("lit")(); printf("%s\n", q16); return 0; }
struct View17 { const std::vector<int> &v17; explicit View17(const std::vector<int> &x17) : v17(x17) {} int sum17() const { int s17 = 0; for (int i17 : v17) s17 += i17; return s17; } };
struct Log17 { std::string &out17; Log17(std::string &o17) : out17(o17) {} void add17(const char *t17) { out17 += t17; } };
struct Two17 { Log17 &l17; int &n17; void hit17() { l17.add17("x"); ++n17; } };
int go17() { std::vector<int> v17{1, 2, 3}; View17 w17(v17); v17.push_back(4); printf("%d\n", w17.sum17()); std::string s17; Log17 l17(s17); l17.add17("ab"); s17 += "c"; l17.add17("d"); int k17 = 0; Two17 t17{l17, k17}; t17.hit17(); k17++; t17.hit17(); printf("%s %d\n", s17.c_str(), k17);
  { int z17 = 5; Two17 u17{l17, z17}; u17.hit17(); printf("%d\n", z17); } return 0; }
struct It18 { std::vector<int> &v18; int i18; int &operator*() { return v18[i18]; } It18 &operator++() { ++i18; return *this; } bool operator!=(const It18 &o18) const { return i18 != o18.i18; } };
struct Rng18 { std::vector<int> &v18; It18 begin() { return {v18, 0}; } It18 end() { return It18{v18, (int)v18.size()}; } };
Rng18 over18(std::vector<int> &v18) { return Rng18{v18}; }
int go18() { std::vector<int> v18{1, 2, 3}; for (int &x18 : over18(v18)) x18 *= 2; int s18 = 0; for (int x18 : Rng18{v18}) s18 += x18; printf("%d\n", s18); return 0; }
template <class T19> struct Mat19 { std::vector<T19> d19; int w19; struct Row19 { Mat19 &m19; int r19; T19 &operator[](int c19) { return m19.d19[r19 * m19.w19 + c19]; } }; Row19 operator[](int r19) { return Row19{*this, r19}; } Mat19(int w19, int h19) : d19(w19 * h19), w19(w19) {} };
int go19() { Mat19<int> m19(3, 2); m19[1][2] = 5; auto r19 = m19[1]; r19[0] = 4; printf("%d %d\n", m19[1][2], m19.d19[3]); return 0; }
class Parser20 { const std::string &src20; size_t pos20 = 0; public: explicit Parser20(const std::string &s20) : src20(s20) {} int num20() { int n20 = 0; while (pos20 < src20.size() && src20[pos20] >= '0' && src20[pos20] <= '9') n20 = n20 * 10 + (src20[pos20++] - '0'); return n20; } bool eat20(char c20) { if (pos20 < src20.size() && src20[pos20] == c20) { ++pos20; return true; } return false; } int expr20() { int v20 = num20(); while (eat20('+')) v20 += num20(); return v20; } };
int eval20(const std::string &s20) { Parser20 p20(s20); return p20.expr20(); } int go20() { std::string t20 = "12+30"; Parser20 p20(t20); printf("%d %d\n", p20.expr20(), eval20("1+2+3")); return 0; }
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
}
