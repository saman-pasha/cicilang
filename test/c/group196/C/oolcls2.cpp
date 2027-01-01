struct P {}; struct Q {}; struct A { void f(P *); int g(const P &); P k(); static P *s; void v(P); };
void A::f(Q *) {}
int A::g(const Q &) { return 0; }
Q A::k() { return Q(); }
Q *A::s;
void A::v(Q) {}
int main() {}
template <class T> struct B; template <> struct B<int> { void f(P *); int g(P &) const; }; void B<int>::f(Q *) {} int B<int>::g(Q &) const { return 0; }
