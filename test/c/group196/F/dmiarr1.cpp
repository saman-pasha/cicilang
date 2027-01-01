struct A { unsigned long w_[1]; A(unsigned long v) : w_{v} {} };
struct B { unsigned long w_[1] = {}; B(unsigned long v) {} B(unsigned long v, int) : w_{v} {} };
int main() { A a(3); B b(4, 1); return a.w_[0] + b.w_[0] - 7; }
struct S { int k; explicit operator int() const { return k; } };
struct N { int a[2]; int z = 4; N(S s) : a{int(s), 2} {} };
int n() { S s{3}; N n(s); return n.a[0] - 3; }
