// a class template's value argument that is no constant expression, or that its parameter's type does not hold, with no macro (1.6.196)
template <int N> struct T { static constexpr int v = N; };
int n = 3; const int cn = 4; int g(); constexpr int cg(int x) { return x + 1; }
template <unsigned char C> struct U { static constexpr int v = C; };
template <const int &R> struct RR { static int get() { return R; } };
template <auto A> struct AA { static constexpr auto v = A; };
template <long L> struct LL { static constexpr long v = L; };

T<n> t0;
T<g()> t5;
T<n + 1> t6;
T<1 / 0> t1;
T<(1 << 33)> t2;
T<2147483647 + 1> t3;
U<300> u1;
U<-1> u2;
LL<9223372036854775807 + 1> l1;
template <class X> struct QQ { X a[2]; };
QQ<T<n>> q1;
int main() {
  T<n + 1> l;
  T<n> l2;
  return 0;
}

constexpr double d = 2.5; T<d> t4;
T<2.5> t8; T<undecl> t9;

