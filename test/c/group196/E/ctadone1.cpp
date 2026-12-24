template <class T> struct Box { T v; Box(T x) : v(x) {} }; template <class T, class U> struct P2 { T a; U b; }; template <class T, class U> P2(T, U) -> P2<T, U>;
void f1() { Box a(1), b(2.5); }
void f2() { Box a{1}, b = 2L, c{3}; }
void f3() { P2 a{1, 2}, b{1, 2.5}; }
Box g1(1), g2('c');
void f4() { Box a(1), b(2), c(3); P2 d{1, 'c'}, e{2, 'd'}; static Box s(1), t(2.0f); }
void f5() { for (Box a(1), b(1.5);;) break; }
int main() { return 0; }
