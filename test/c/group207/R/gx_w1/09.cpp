struct A { int v; operator int() const { return v; } }; struct S { double d; }; int main() { A a{4}; S s{a}; double x[2] = {a, a}; return (int)(s.d + x[1]) - 8; }
