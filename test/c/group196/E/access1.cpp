class K { int k; void f(); static int s; enum E { e1 }; typedef int T; struct In {}; int arr[3]; public: int p; protected: int q; int g() { return k; } private: int z;
  int late;
  K();
  ~K();
public:
  K(int);
};
struct S { int a; private: int b; S(int); };
int f1(K &x) { return x.k; }
int f2(K &x) { x.f(); return x.late; }
int f3(K &x) { return x.q; }
int f3b(K &x) { return x.arr[0]; }
int f4() { return K::s; }
int f5() { return K::e1; }
int f6() { K::T t = 1; return t; }
int f7() { K::In i; return 0; }
int f8(K &x) { return x.g(); }
int f9(S &x) { return x.b; }
S f10() { S s(1); return s; }
struct D : K { int h() { return z; } };
class Priv { int v; }; struct E2 : private S { }; int f11(E2 &e) { return e.a; }
template <class T> class TT { T t; int n() { return 0; } }; int f12(TT<int> &t) { return t.t; } int f13(TT<int> &t) { return t.n(); }
int f14() { K x(1); return 0; }
