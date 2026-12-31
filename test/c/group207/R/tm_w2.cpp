extern "C" int printf(const char *, ...);
template <int N1> struct A1 { int k1; };
template <> struct A1<0> { int *p1 = 1.5; };
int go1() { }
struct E2 { E2(int); };
template <class T2> struct A2 { int k2; };
template <> struct A2<int> {
  E2 e2{};
  int &r2 = 5;
};
struct B2 { E2 e2{}; };
int go2() { }
template <class T3> struct A3 { int k3; };
template <> struct A3<int> {
  int *p3 = 1.5;
};
A3<int> a3, b3;
int go3() { A3<int> c3; return A3<int>().p3 != nullptr; }
template <int N4> struct A4 { A4<N4 - 1> m4; };
template <> struct A4<0> { int *p4 = 1.5; };
A4<2> x4;
int go4() { }
int main() { return 0; }
