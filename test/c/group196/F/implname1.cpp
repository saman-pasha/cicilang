struct R { int q; }; namespace n { struct P { int a; }; struct Pc { Pc(int *); }; } struct S { struct In { int a; }; struct Ic { Ic(int *); Ic &operator=(int *); }; };
void f(R r, S::In i, n::P p) { S::In x = r; n::P y = r; n::Pc z = r; S::Ic w = r; i = r; p = r; n::Pc zz(1); S::Ic ww(r); }
void g(S::Ic c, R r) { c = r; }
