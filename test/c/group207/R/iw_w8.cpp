extern "C" int printf(const char *, ...);
template<class T1> struct A1{ template<class U1> A1(U1)->A1<U1>; };
int go1(){}
template<class T2, T2 V2> struct A2{};
int go2(){ A2<int*,3> a2; }
struct B0_3 { struct In3 { static int v3; }; typedef In3 TI3; enum E3 { a3, b3 }; }; struct D3 : B0_3 { }; int a3 = D3::In3::v3, b3 = D3::TI3::v3, c3 = D3::a3, d3 = D3::E3::b3, e3 = D3::E3::z3, f3 = D3::B0_3::In3::v3; int go3() { return D3::None3::v3; }
int main() { return 0; }
