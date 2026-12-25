struct A { int a; A(int x) : a(x) {} }; struct M { int m = 7; };
struct E : A, M { using A::A; }; struct G : M, A { using A::A; }; struct H : M, A { H(int x) : A(x) {} };
int main() { E e(4); G g(5); H h(6); return e.a + e.m + g.a + g.m + h.a + h.m - 36; }
