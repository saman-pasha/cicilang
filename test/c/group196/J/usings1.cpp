// a using of a name that its namespace has not, in a member's and a closure's body (1.6.214)
namespace N1 { int f(); namespace N2 { int g(); } }
void a1() { using N1::zz; }
struct Q { int m() { using N1::zz; return 0; } Q() { using N1::N2::yy; } };
template<class T> struct R { int m() { using N1::zz; return 0; } };
template<class T> int R2(T t) { using N1::zz; return 0; }
int u(R<int> &r) { auto l = [] { using N1::zz; return 1; }; return 0; }
struct Q2 { int m(); int k() { using N1::f; using N1::N2::g; return f() + g(); } }; int Q2::m() { using N1::zz; return 0; }
