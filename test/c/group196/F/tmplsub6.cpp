enum E { E0, E1 }; namespace op { template <class X, class = typename X::type> int h(X a) { return 1; } int h(int a) { return a + 40; } }
int main() { int q = op::h(E1); return q; }
