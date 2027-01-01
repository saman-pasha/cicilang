extern "C" int printf(const char *, ...);
template <int A1, int B1> struct q1 { static constexpr bool v1 = A1 == B1; };
int go1() { static_assert(q1<1, 1>::v1 && q1<2, 2>::v1 && q1<3, 4>::v1 && q1<5, 5>::v1); }
template <int A2, int B2> struct q2 { static constexpr bool v2 = A2 == B2; };
int go2() { static_assert(q2<1, 1>::v2 && !q2<2, 2>::v2 && q2<3, 3>::v2); }
int main() { return 0; }
