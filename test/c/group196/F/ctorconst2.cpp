struct Z { const int q; int w; int s() const { return q + w; } };
struct D : Z { D(int a) : Z{a, 8} {} };
struct R { int &r; }; struct E : R { E(int &x) : R{x} {} }; struct P { const int a[2]; Z z; }; struct F : P { F() : P{{1, 2}, {3, 4}} {} };
int main() { int i = 5; D d(7); E e(i); F f; e.r = 6; return d.s() - 15 + i - 6 + f.a[1] - 2 + f.z.w - 4; }
