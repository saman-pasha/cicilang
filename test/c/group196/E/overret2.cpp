struct B {}; struct B2 : B {}; struct B3 : B, B2 {};
template <class T> struct X { virtual T f() { return T(); } virtual T *g() { return 0; } virtual ~X() {} };
struct Y1 : X<int> { long f() { return 1; } };
struct Y2 : X<B> { B2 *g() { return 0; } };
struct Y3 : X<B> { int *g() { return 0; } };
struct Q { virtual B *f(); }; struct Q1 : Q { B3 *f(); };
struct W { virtual int f(int); virtual int g() const; }; struct W1 : W { long f(char); long g(); }; struct W2 : W1 { long g() const; };
typedef int I; struct T1 { virtual I f(); virtual const int g(); }; struct T2 : T1 { int f(); int g(); };
auto lam() { struct L : Q { char *f() { return 0; } }; return 1; }
int main() { Y2 y; return y.g() != 0; }
