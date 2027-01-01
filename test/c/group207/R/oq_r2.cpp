#include <compare>
#include <string>
#include <vector>
extern "C" int printf(const char *, ...);
struct Frac1 { long n1, d1; Frac1(long n1 = 0, long d1 = 1) : n1(n1), d1(d1) { } friend Frac1 operator+(const Frac1 &a1, const Frac1 &b1) { return Frac1(a1.n1 * b1.d1 + b1.n1 * a1.d1, a1.d1 * b1.d1); } friend Frac1 operator*(const Frac1 &a1, const Frac1 &b1) { return Frac1(a1.n1 * b1.n1, a1.d1 * b1.d1); } Frac1 operator-() const { return Frac1(-n1, d1); } Frac1 &operator+=(const Frac1 &o1) { return *this = *this + o1; } bool operator==(const Frac1 &o1) const { return n1 * o1.d1 == o1.n1 * d1; } std::strong_ordering operator<=>(const Frac1 &o1) const { return n1 * o1.d1 <=> o1.n1 * d1; } explicit operator double() const { return double(n1) / d1; } explicit operator bool() const { return n1 != 0; } };
struct Str1 { std::string s1; Str1(const char *p1) : s1(p1) { } Str1(std::string p1) : s1(std::move(p1)) { } Str1 &operator+=(const Str1 &o1) { s1 += o1.s1; return *this; } friend Str1 operator+(Str1 a1, const Str1 &b1) { a1 += b1; return a1; } friend bool operator==(const Str1 &, const Str1 &) = default; char operator[](size_t i1) const { return s1[i1]; } char &operator[](size_t i1) { return s1[i1]; } bool operator!() const { return s1.empty(); } };
struct Vec1 { double x1, y1; friend Vec1 operator*(double k1, Vec1 v1) { return {k1 * v1.x1, k1 * v1.y1}; } friend Vec1 operator*(Vec1 v1, double k1) { return k1 * v1; } friend double operator*(Vec1 a1, Vec1 b1) { return a1.x1 * b1.x1 + a1.y1 * b1.y1; } auto operator<=>(const Vec1 &) const = default; Vec1 &operator*=(double k1) { x1 *= k1; y1 *= k1; return *this; } };
struct It1 { const int *p1; int operator*() const { return *p1; } It1 &operator++() { ++p1; return *this; } It1 operator++(int) { It1 t1 = *this; ++p1; return t1; } bool operator==(const It1 &) const = default; long operator-(It1 o1) const { return p1 - o1.p1; } It1 operator+(long k1) const { return {p1 + k1}; } friend It1 operator+(long k1, It1 i1) { return i1 + k1; } };
int go1() {
  Frac1 a1(1, 2), b1(1, 3); a1 += b1; a1 += 1; printf("%ld/%ld %d %d %d %d %.3f %d\n", a1.n1, a1.d1, a1 == b1, a1 != b1, a1 < 2, 1 < a1, (double)(a1 * 2 + 1), !a1); printf("%d %d\n", (a1 <=> b1) > 0, Frac1(2, 4) == Frac1(1, 2));
  Str1 s1("ab"); s1 += "cd"; Str1 t1 = s1 + "ef" + Str1("g"); t1[0] = 'X'; const Str1 &ct1 = t1; printf("%s %c %d %d %d\n", t1.s1.c_str(), ct1[1], t1 == s1, t1 != s1, !t1);
  Vec1 v1{1, 2}, w1 = 2 * v1, u1 = w1 * 0.5; w1 *= 3; printf("%g %g %g %g %d %d %d\n", w1.x1, w1.y1, u1 * v1, (v1 * w1), u1 == v1, v1 < w1, v1 >= w1);
  int arr1[] = {1, 2, 3, 4}; int sum1 = 0; for (It1 i1{arr1}, e1{arr1 + 4}; i1 != e1; ++i1) sum1 += *i1; It1 i1{arr1}; int f1 = *i1++; printf("%d %d %d %ld %d %d\n", sum1, f1, *i1, It1{arr1 + 4} - i1, *(i1 + 2), *(1 + i1)); return 0; }
enum E2 { e0_2, e1_2 }; enum class F2 { f0_2 };
struct A2 { A2(const char *) { } A2() { } int operator+=(int) & { return 1; } }; struct C2 { operator int() const { return 1; } operator bool() const { return true; } };
struct D2 { operator double() const { return 1.5; } }; struct P2 { operator const char *() const { return "xyz"; } };
int go2() { int i2 = 1; double x2 = 1; C2 c2; D2 d2; P2 p2; i2 += d2; x2 += d2; i2 <<= D2() > 1 ? 1 : 2; const char *s2 = "abc"; s2 += 1; printf("%d %.1f %s %c %c\n", i2, x2, s2, *p2, p2[1]); printf("%d %d %d\n", (int)(p2 - p2), p2 + 1 == p2, !p2); E2 e2 = e1_2; printf("%d %d %d\n", e2 + 1, e2 == e1_2, e2 | 2); i2 = e2; i2 += e2; printf("%d %d\n", i2, F2::f0_2 == F2::f0_2); return 0; }
struct A3 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } int a3 = 0; }; struct B3 : A3 { int b3 = 0; }; struct D3 : A3 { int operator()(const A3 &) const { return 2; } };
template <class U3, class W3> int goo3(U3 &&u3, W3 &&w3) { if constexpr (requires { static_cast<U3 &&>(u3)(static_cast<W3 &&>(w3)); }) return static_cast<U3 &&>(u3)(static_cast<W3 &&>(w3)); else return -1; }
int go3() { int i3 = 1; const B3 cb3; B3 b3; const A3 ca3; printf("%d %d %d %d\n", goo3(cb3, i3), goo3(b3, i3), goo3(D3{}, ca3), goo3(B3{}, 1)); return 0; }
struct C4 { operator int() const { return 1; } int operator[](short *) & { return 2; } }; template <class U4, class W4> int goo4(U4 &&u4, W4 &&w4) { if constexpr (requires { static_cast<U4 &&>(u4)[static_cast<W4 &&>(w4)]; }) return static_cast<U4 &&>(u4)[static_cast<W4 &&>(w4)]; else return -1; }
int go4() { C4 c4; const char *s4 = "ab"; printf("%d %d %c\n", goo4(c4, s4), goo4(s4, c4), c4[s4]); return 0; }
struct A5 { int operator()(int) const & { return 8; } }; struct B5 : A5 { int b5 = 0; }; struct C5 { int operator()(const A5 &) const { return 2; } };
int go5() { int i5 = 1; const B5 cb5; const A5 ca5; auto g5 = [](auto &&u5, auto &&w5) { return static_cast<decltype(u5)>(u5)(static_cast<decltype(w5)>(w5)); }; printf("%d ", g5(cb5, i5)); printf("%d\n", g5(C5{}, ca5));
  auto h5 = [](auto &&u5, auto &&w5) { if constexpr (requires { static_cast<decltype(u5)>(u5)(static_cast<decltype(w5)>(w5)); }) return 1; else return -1; }; printf("%d %d\n", h5(cb5, i5), h5(C5{}, ca5)); return 0; }
struct C6 { operator int() const { return 1; } }; 
template <class U6, class W6> constexpr bool k6 = requires(U6 u6, W6 w6) { u6[w6]; };
int go6() { return k6<C6, const char *> ? 0 : 1; }
struct C7 { operator int() const { return 1; } }; 
template <class U7, class W7> constexpr bool k7 = requires(U7 u7, W7 w7) { w7[u7]; };
int go7() { return k7<C7, const char *> ? 0 : 1; }
struct C8 { operator int() const { return 1; } }; 
template <class U8, class W8> constexpr bool k8 = requires(U8 u8, W8 w8) { u8[w8]; };
int go8() { return k8<int, const char *> && k8<int *, long> && !k8<int, int> && !k8<C8, int> && !k8<int *, double> && !k8<int *, int *> ? 0 : 1; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
}
