struct V { int v; V(int x) : v(x) {} }; struct P { int p = 2; }; template <class T> struct Box { T t; Box(T x) : t(x) {} };
struct M : Box<int>, Box<long> { using Box<int>::Box; M(long l) : Box<int>(1), Box<long>(l) {} }; struct W : P, Box<char> { using Box<char>::Box; W(int, int) : Box<char>('z') {} }; namespace n { struct A { int a; A(int x) : a(x) {} }; } struct X : n::A, P { using n::A::A; };
int main() { M m(5L); W w('c'); W u(1, 2); X x(8); return m.Box<long>::t + (int)m.Box<int>::t + (w.t == 'c') + (u.t == 'z') + w.p + x.a + x.p - 20; }
