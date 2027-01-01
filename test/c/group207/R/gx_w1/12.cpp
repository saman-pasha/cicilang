struct A { int k; operator int() const { return k; } explicit operator double() const { return k + .5; } }; struct S { double d; }; int main() { A a{4}; S s{a}; }
