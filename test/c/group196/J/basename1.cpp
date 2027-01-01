// bases that name no class (1.6.214)
struct S { int a; }; namespace N { struct Q { int a; }; }
struct A8 : N9::X { };
struct A9 : N::zz { };
struct AA : N::Q { }; struct AB : S::kk { };
template<class T> struct TF; struct AC : TF<int> { };
struct C { C() : y(1) { } int x; };
struct D : S { D() : zz(1) { } };
int f() { return nosuch; }
