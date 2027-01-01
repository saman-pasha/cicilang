struct F; class A { A() : k(3) {} int k; friend struct F; public: int get() const { return k; } }; struct F { A a; }; int main() { F f; return f.a.get() - 3; }
