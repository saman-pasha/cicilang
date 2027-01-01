struct S { int a, b; }; struct B { int x; int y; };
struct C1 : B { C1() : B{3} {} C1(int) : B{3, 5} {} C1(char) : B{} {} };
template <class T> struct T1 : T { T n; T1(int k) : T{k, 8}, n{k} {} T1(char) : T{}, n{4, 2} {} template <class... A> T1(long, A... a) : T{a...}, n{a...} {} };
T1<S> t(1), u('a'), v(1L, 2, 3);
