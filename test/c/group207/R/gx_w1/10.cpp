struct A { double v; operator double() const { return v; } }; int main() { A a{4}; int i{a}; float f{a}; }
