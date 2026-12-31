extern "C" int printf(const char *, ...);
struct A1 { struct B1; int k1; }; struct C1 : A1 { }; struct A1::B1 { C1 c1; int z1; };
int go1() { A1::B1 b1{{{4}}, 5}; return b1.c1.k1 + b1.z1; }
struct A2 { struct B2; B2 *p2; }; struct A2::B2 { int z2 = 3; }; struct D2 { A2::B2 b2; int y2 = 4; }; struct E2 { D2 d2; };
int go2() { E2 e2; return e2.d2.b2.z2 + e2.d2.y2; }
struct A3 { struct B3; struct B2_3; }; struct K3{int a3 = 1;}; struct A3::B3 { int v3=2; }; struct A3::B2_3 { K3 k3; B3 b3; };
int go3() { A3::B2_3 b3; return b3.k3.a3 + b3.b3.v3; }
struct A4 { struct B4; struct B2_4; }; struct K4{int a4 = 1;}; struct A4::B4 { K4 l4; int v4=2; }; struct A4::B2_4 { K4 k4; B4 b4; B4 *q4 = &b4; int f4() { return q4->v4 + b4.l4.a4; } };
int go4() { A4::B2_4 b4; return b4.k4.a4 + b4.b4.v4 + b4.f4(); }
struct Os5 { int k5 = 0; Os5 &operator<<(int x5) { k5 = x5; return *this; } Os5 &operator<<(long x5) { k5 = x5 + 1; return *this; } Os5 &operator<<(double x5) { k5 = 3; return *this; } }; Os5 co5;
struct In5{ operator int()const{return 5;} }; Os5&operator<<(Os5&o5,In5){return o5 << 77L;}
int go5(){ In5 i5; co5<<i5; return co5.k5; }
template <class T6> struct Os6 { T6 k6 = 0; Os6 &operator<<(int x6) { k6 = x6; return *this; } Os6 &operator<<(long x6) { k6 = x6 + 1; return *this; } }; template <class T6> Os6<T6> &operator<<(Os6<T6> &o6, const char *) { o6.k6 = 50; return o6; } template <class T6> Os6<T6> &operator<<(Os6<T6> &o6, char) { o6.k6 = 51; return o6; } Os6<int> co6;
struct In6{ operator int()const{return 5;} }; Os6<int>&operator<<(Os6<int>&o6,In6){return o6 << "in";}
int go6(){ In6 i6; co6<<i6; return co6.k6; }
struct A7{ int k7; A7():k7(0){} template<class T7> A7(T7&&):k7(1){} A7(const A7&):k7(2){} };
int go7(){ A7 a7; A7 b7(a7); const A7 c7; A7 d7(c7); A7 e7 = a7; A7 f7(static_cast<A7 &&>(a7)); return b7.k7 + d7.k7 * 10 + e7.k7 * 100 + f7.k7 * 1000 - 1000; }
struct A8{ int k8; A8():k8(0){} A8(const A8&):k8(2){} A8(A8&):k8(1){} };
int go8(){ A8 a8; A8 b8(a8); const A8 c8; A8 d8(c8); A8 e8 = a8; A8 f8{a8}; return b8.k8 + d8.k8 * 10 + e8.k8 * 100 + f8.k8; }
struct A9{ int k9; A9():k9(0){} A9(A9&):k9(1){} A9(const A9&):k9(2){} }; int g9(A9 a9) { return a9.k9; } struct H9 { A9 a9; H9(A9 &x9) : a9(x9) {} H9(const A9 &x9, int) : a9(x9) {} };
int go9(){ A9 a9; A9 b9(a9); const A9 c9; A9 d9(c9); H9 h9(a9), i9(a9, 1); return b9.k9 + d9.k9 * 10 + g9(a9) * 100 + h9.a9.k9 + i9.a9.k9 * 4; }
template<class T10> int v10(T10,...){return 1;} template<class T10,class...U10> int v10(T10,U10...){return 2;} template <class T10> int w10(T10, ...) { return 3; } template <class T10, class U10> int w10(T10, U10) { return 4; }
int go10(){ return v10(1,2) + v10(1) * 10 + w10(1, 2) * 100 - 300; }
template<class T11> int v11(T11, int){return 1;} template<class T11,class...U11> int v11(T11,U11...){return 2;} template <class... U11> int v11(U11...) { return 3; } template <class T11, class... U11> int z11(T11, T11, U11...) { return 4; } template <class T11, class... U11> int z11(T11, U11...) { return 5; }
int go11(){ return v11(1,2) + v11(1) * 10 + v11() * 100 - 300 + z11(1, 2) * 2 + z11(1, 'a') * 20; }
template<class T12, class... U12> int v12(const T12 &, const U12 &...){return 1;} template<class T12,class...U12> int v12(T12 &&,U12 &&...){return 2;} int v12(int, int) { return 3; }
int go12(){ int i12 = 0; return v12(1,2) + v12(i12, 2L) * 10 + v12(1, 2.5) * 100; }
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
}
