struct A { };
struct C1 : D1 { int a; };
struct C2 : public D2 { int a; };
struct C3 : A, D3 { int a; };
struct C4 : D4<int> { int a; };
int D5; struct C5 : D5 { int a; };
template <class T> struct C6 : D6<T> { int a; };
template <class T> struct C7 : A, D7 { int a; };
class C8 : public { int a; };
struct C9 { C9() : { } int a; };
int f(C1 *c) { return c->a + undecl; }
