// an lvalue that an rvalue reference takes not, a const one for a qualifier that the reference drops
struct A { int k; }; struct B : A { }; const A ca = {1}; const B cb = {}; A a0; volatile int vi;
const int &r2 = 5; int &&r3 = r2;
int x; const int cx = 1; int &&r4 = x; int &&r5 = cx; const int &&r6 = cx; long &&r7 = x; const volatile int &r8 = cx; int &r9 = cx;
void f() { const int &a = 1; int &&b = a; int &&c = cx; A &&d = ca; A &&e = cb; A &&g = a0; int &&h = vi; const int &&i = vi; A &&j = (const A &) a0; }
const int &gc(); const A &ga(); int &gi(); int &&k1 = gc(); A &&k2 = ga(); int &&k3 = gi(); const int cv(); int &&k4 = cv();
const int *const cp = 0; const int *&&q1 = cp; int *&&q2 = cp;
A &&ret() { return ca; } struct M { int &&m; M() : m(cx) { } }; void t(int &&); void u() { t(cx); t(x); auto l = [](A &&) { }; l(ca); }
void w(A &&); void w2(A &&, int); struct Z { void m(A &&); void m2(int &&); void m2(int &&, int); static void s(A &&); }; template <class T> void tt(A &&, T);
void w3(Z z) { w(ca); w(cb); w2(ca, 1); w(a0); z.m(ca); z.m(cb); z.m2(cx); Z::s(ca); tt(ca, 1); const volatile A cva{}; w(cva); const int &r = 1; z.m2(r, 1); }
