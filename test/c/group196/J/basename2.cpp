// bases that are incomplete, final, unions and scalars (1.6.214)
struct I; typedef int T1; struct S { int a; }; enum E0 { e0 }; union UU { int a; };
struct A1 : nosuch { };
struct A2 : A2 { };
struct A3 : I { };
struct A4 : T1 { };
struct A5 : public S, private nosuch2 { int x; };
struct A6 : E0 { };
struct A7 : UU { };
struct A8 : N9::X { };
struct A9 final { }; struct B1 : A9 { };
struct B2 : S, S { };
template<class T> struct TT : T { }; template<class T> struct TU : nosuch3 { };
int main() { struct L1 : nosuch4 { }; struct L3 : L3 { }; struct L4 : T1 { }; struct L5 : S { int k; } l; l.k = 1; l.a = 2; return l.k - 1; }
