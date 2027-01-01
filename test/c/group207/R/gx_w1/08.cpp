struct A { int v; explicit operator int() const { return v; } }; int main() { A a{4}; double d{a}; }
