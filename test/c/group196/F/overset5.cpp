int g(int a) { return a + 1; } int g(double a) { return 40; } template <class T> T h(T a) { return a * 2; } typedef int (*FP)(int); struct S { FP f; int k; }; namespace n { int g(int) { return 9; } int g(long) { return 10; } }
struct K { FP p; FP q; K() : p(g), q{h} {} K(int) : p{n::g}, q(&h) {} }; int main() { K k, l(1); return k.p(1) + k.q(2) + l.p(3) + l.q(4); }
