struct A { int k; operator int() const { return k; } explicit operator double() const { return k + .5; } }; int main() { A a{4}; double e = {a}; }
