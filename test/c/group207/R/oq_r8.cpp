extern "C" int printf(const char *, ...);
struct R1 { int &r1; operator int &() const { return r1; } }; struct D1 { operator double() const { return 2.5; } }; struct L1 { operator long() const { return 1; } operator double() const { return 2; } }; struct Pp1 { int *&p1; operator int *&() const { return p1; } }; enum E1 { e0_1, e1_1 }; struct G1 { operator E1() const { return e1_1; } };
struct A1 { int v1; A1(int i1) : v1(i1) { } }; int operator-=(unsigned, const L1 &) { return 5; } A1 &operator+=(A1 &a1, int i1) { a1.v1 += i1; return a1; } int operator*=(double &d1, const A1 &a1) { d1 *= a1.v1; return 9; }
template <class U1, class W1> constexpr bool mi1 = requires(U1 &&u1, W1 &&w1) { static_cast<U1 &&>(u1) -= static_cast<W1 &&>(w1); }; template <class U1, class W1> constexpr bool orr1 = requires(U1 &&u1, W1 &&w1) { static_cast<U1 &&>(u1) | static_cast<W1 &&>(w1); }; template <class U1, class W1> constexpr bool oe1 = requires(U1 &&u1, W1 &&w1) { static_cast<U1 &&>(u1) |= static_cast<W1 &&>(w1); }; template <class U1> constexpr bool in1 = requires(U1 &&u1) { ++static_cast<U1 &&>(u1); };
int go1() { int i1 = 1, a1[4] = {1, 2, 3, 4}; int *p1 = a1; R1 r1{i1}; Pp1 q1{p1}; D1 d1; L1 l1; G1 g1; A1 v1(3); double x1 = 2; r1 += 4; r1 -= d1; ++r1; r1++; printf("%d ", i1); r1 <<= 1; r1 |= g1; printf("%d ", i1); q1 += 2; printf("%d ", *p1); --q1; q1 -= g1; printf("%d ", *p1); p1 += l1; printf("%d ", *p1); i1 += g1; x1 += d1; printf("%d %.1f ", i1, x1); v1 += r1; v1 += g1; printf("%d %d %.1f\n", v1.v1, x1 *= v1, x1);
  printf("%d%d%d%d%d%d%d%d%d%d%d%d\n", mi1<double &, L1 &>, mi1<int &, L1 &>, mi1<unsigned, L1>, mi1<R1 &, const char *>, mi1<R1 &, D1>, mi1<A1 &, int>, orr1<L1 &, int>, orr1<D1, int>, oe1<R1 &, int *>, oe1<int *&, R1 &>, oe1<R1 &, D1>, in1<D1 &>); printf("%d%d%d%d\n", in1<R1 &>, in1<L1 &>, in1<A1 &>, in1<Pp1>); return 0; }
struct L2 { operator long() const { return 1; } operator double() const { return 2; } }; struct P2 { operator int *() const { static int a2[3] = {5, 6, 7}; return a2; } operator int() const { return 1; } }; struct Q2 { operator const char *() const { return "xyz"; } };
int go2() { L2 l2; P2 p2; Q2 q2; int a2[3] = {1, 2, 3}; int *b2 = a2; printf("%d %d %d %d\n", *(b2 + l2), *(l2 + b2), b2[l2], l2[b2]); printf("%d %c %c %d\n", *p2, *(q2 + 1), q2[2], (int)(q2 - q2)); b2 += 1; printf("%d %d\n", b2 > a2, *b2); return 0; }
struct C3 { operator long() const { return 1; } operator double() const { return 1; } int operator!() const { return 4; } };
int go3() { C3 c3; return !c3 - 4; }
template <class T4> T4 &&dv4();
struct Check4 { template <class D4> static int test4(D4 (&&)[1]); template <class D4, class S4> static auto apply4(int) -> decltype(test4<D4>({dv4<S4>()})); template <class D4, class S4> static char apply4(...); };
int go4() { return sizeof(Check4::apply4<int, double>(0)) == 1 ? 0 : 1; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
}
