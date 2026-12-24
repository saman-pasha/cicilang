struct X { int k; X(int i) : k(i) {} }; struct Z { int a; Z(int i) : a(i) {} };
template <class... B> struct Mx : B... { Mx(B... b) : B(b)... {} }; template <class... B> struct My : B... { template <class... U> My(U... u) : B(u)... {} }; template <class... Ts> struct Mz : Ts... { Mz(const Ts &...t) : Ts(t)... {} };
template <class... B> struct Mn : B... { Mn() : B(7)... {} }; int main() { Mn<X, Z> mn; if (mn.k + mn.a != 14) return 9; Mx<X, Z> m(X(3), Z(4)); My<X, Z> n(5, 6); Mz<X, Z> o(X(1), Z(2)); return m.k * 10 + m.a - 34 + n.k * 10 + n.a - 56 + o.k * 10 + o.a - 12; }
