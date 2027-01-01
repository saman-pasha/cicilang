extern "C" int printf(const char *, ...);
struct A1 { void operator delete(void *) = delete; }; int go1() { A1 *p1 = nullptr; delete p1; }
struct A2 { int f2() { return 1; } }; int A2::f2() { return 1; } int go2() { }
struct A3 { int f3() { return B3::v3; } }; struct B3 { static int v3; }; int go3() { }
struct A4 { void f4(); }; struct B4 { friend void A4::g4(); }; int go4() { }
struct A5 { friend class B5 {}; }; int go5() { }
struct A6 { int v6 : 3; }; int go6() { A6 a6; auto p6 = &A6::v6; }
struct A7 { int v7 : 3; }; int go7() { return sizeof(A7::v7); }
constexpr int f8(double x8) { return x8; } template <int N8> struct S8 {}; int go8() { S8<f8(1.5) - zz8> s8; }
struct A9 { explicit(zz9) A9(int) {} }; int go9() { }
int go10() { int i10 = int(1, 2); }
struct E11 { };
[[no_unique_address11]] int x11;
[[no_unique_address11]] void f11();
struct [[no_unique_address11]] Q11 { };
struct S11 {
  [[no_unique_address11]] E11 e11;
  [[no_unique_address11]] int b11 : 3;
  [[no_unique_address11]] static int s11;
  [[no_unique_address11]] void m11();
  int v11 [[no_unique_address11]];
};
void g11([[no_unique_address11]] int p11) {
  [[no_unique_address11]] int y11 = 1;
}
int go11() { }
struct A12 { void operator delete(void *) = delete; };
struct B12 : A12 { };
struct C12 { void *operator new(decltype(sizeof 0)) = delete; void operator delete(void *); void operator delete[](void *) = delete; };
struct D12 : A12 { void operator delete(void *) { } };
int go12() {
  A12 *p12 = nullptr; delete p12;
  B12 *q12 = nullptr; delete q12;
  ::delete p12;
  D12 *d12 = nullptr; delete d12;
  C12 *c12 = nullptr; delete c12;
  delete[] c12;
  return 0;
}
struct A13 { int f13() { return 1; }
  int g13(int a13) const { return a13; }
  int g13(int a13);
  void h13(char c13) { }
  A13(int x13) { }
  ~A13() { }
  A13 &operator=(const A13 &) { return *this; }
  static int s13() { return 2; }
  operator int() { return 1; }
};
int A13::f13() { return 1; }
int A13::g13(int a13) const { return a13; }
int A13::g13(int a13) { return a13; }
void A13::h13(int c13) { }
A13::A13(int x13) { }
A13::~A13() { }
A13 &A13::operator=(const A13 &) { return *this; }
int A13::s13() { return 2; }
A13::operator int() { return 1; }
template <class T13> struct B13 { T13 f13(T13 t13) { return t13; } T13 g13(); };
template <class T13> T13 B13<T13>::f13(T13 t13) { return t13; }
template <class T13> T13 B13<T13>::g13() { return T13(); }
namespace n13 { struct C13 { void k13() { } void m13(); }; }
void n13::C13::k13() { }
void n13::C13::m13() { }
int go13() { }
struct A14 { A14(int x14); ~A14(); operator int(); A14 &operator=(const A14 &); };
A14::A14(int x14) { }
A14::A14(int x14) { }
A14::~A14() { }
A14::~A14() { }
A14::operator int() { return 1; }
A14::operator int() { return 1; }
A14 &A14::operator=(const A14 &) { return *this; }
A14 &A14::operator=(const A14 &) { return *this; }
int go14() { }
constexpr int f15(double x15) { return x15; }
template <int N15> struct S15 { };
template <auto N15> struct T15 { };
int go15() {
  S15<f15(1.5) - zz15> s15;
  S15<1 + yy15> t15;
  T15<xx15 * 2> u15;
  S15<f15(1.5) - 1> v15;
}
struct A16 { explicit(zz16) A16(int) { } explicit(true) A16(char) { } };
int go16() { }
enum class E17 { A17 }; enum F17 { B17 }; struct C17 { constexpr operator int() const { return 1; } };
template <int N17> struct S17 { };
template <bool N17> struct T17 { };
int go17() {
  S17<E17::A17> s17;
  S17<B17> t17;
  T17<E17::A17> u17;
  S17<C17{}> v17;
  S17<(int)E17::A17> w17;
  S17<nullptr> x17;
}
int go18() {
  int i18 = int(1, 2);
  double d18 = double(1, 2, 3);
  int j18 = int();
  int k18 = int(3);
  unsigned char c18 = static_cast<unsigned char>(1), e18 = (unsigned char)(1, 2);
  typedef int I18; int l18 = I18(1, 2);
  int *p18 = new int(1, 2);
}
int main() { return 0; }
