struct S { int v = 1; S() {} }; struct C1 { int v; C1(int x) : v(x) {} }; struct A1 { int x, y; };
template <class T> void a2(T &);
int main() { S s;
 a2(static_cast<S &&>(s)); }
