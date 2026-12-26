struct B { int b = 1; }; struct S : B { int s = 2; S() {} }; const S cmk(); S mk(); struct Z; template <class T> struct Vt { T t; };
void f(S &);
void f(Z *);
void g(B &);
void g(Z *);
template <class T> void h(const Vt<T> &);
template <class T> void k(const T *);
template <class T> void k(Vt<T> &);
int main() { const S cs; const int ci = 1;
 f(cmk());
 f(cs);
 g(cmk());
 g(cs);
 g(mk());
 h(cs);
 h(cmk());
 k(ci); }
