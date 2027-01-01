extern "C" int printf(const char *, ...);
struct V1 { int k; bool operator==(const V1 &p) = default; int operator!=(const V1 &) const = default; auto operator==(const V1 &) const = default; int operator<=>(const V1 &) const = default; friend bool operator<(V1 &, V1 &) = default; friend bool operator>(const V1, const V1) = default; bool operator<=(const V1) const = default; };
int go1() { return 0; }
namespace n2 { struct W2 { int k; }; struct V2 { int k; bool operator==(W2 p) const = default; bool operator!=(const W2 &p) const = default; friend bool operator==(W2 p, W2 q) = default; bool operator<(const V2 *p) const = default; bool operator>(const volatile V2 &p) const = default; typedef V2 S2; bool operator>=(S2 p) const = default; bool operator<=(const S2 &p) const = default; }; }
int go2() { return 0; }
struct V3 { int k; bool operator==(V3 &&) const = default; friend auto operator<=>(V3 &&, V3 &&) = default; template <class T> bool operator==(const T &) const = default; static bool operator==(const V3 &, const V3 &) = default; };
int go3() { return 0; }
struct V4 { int k; const bool operator==(const V4 &) const = default; bool &operator!=(const V4 &) const = default; decltype(auto) operator<=>(const V4 &) const = default; const auto operator<=>(const V4 &) const volatile = default; };
int go4() { return 0; }
struct X5 { int k; static bool operator<(const X5 &, const X5 &) { return 1; } static operator int() { return 1; } static int operator+(int) { return 1; } };
int go5() { return 0; }
struct V6 { int k; decltype(auto) operator<=>(const V6 &) const = default; };
struct W6 { int k; const auto operator<=>(const W6 &) const = default; };
int go6() { return 0; }
struct A7 { int k; bool operator==(const A7 &) const = delete; }; struct B7 : A7 { bool operator==(const B7 &) const = default; }; struct C7 { B7 b; bool operator==(const C7 &) const = default; };
struct D7 { union { int a; float b; }; bool operator==(const D7 &) const = default; };
struct E7 { int k; bool operator==(const E7 &) const; bool operator==(int) const; }; struct F7 { E7 e; bool operator==(const F7 &) const = default; };
class P7 { private: bool operator==(const P7 &) const = default; protected: bool operator<(const P7 &) const; }; struct Q7 : P7 { bool operator==(const Q7 &) const = default; };
int go7() { C7 c{}; D7 d{}; F7 f{}; bool x = c == c; bool y = d != d; bool z = f == f; return 0; }
int main() { return 0; }
