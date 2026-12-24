template <class T, int K> struct Buf { T v[K]; int cap() const { return K; } };
template <class T, class V> struct Pt { T t; V v; };
Buf<int> bad; Pt<int> bad2;
struct S { template <class A> struct Px { A a; }; template <int N> using Iq = Px<char[N]>; int f() { Px<int, int> a; return 0; } int g() { Iq<3, 4> b; return 0; } int h() { Px<5> c; return 0; } int i() { Iq<int> d; return 0; } int j() { Px<> e; return 0; } };
int f() { S::Px<int, int> a; return 0; }
