/* ... C++20's designators out of order (1.6.196) */
struct P { int a; int b; };
struct D { int a = 1; int b = 2; };
template <class T> int f(T t) { P p = { .b = 1, .a = 2 }; D d = { .b = 1, .a = 2 }; return p.a + d.a + (int)t; }
int main() { return f(1) + f(2.5) + f('c'); }
