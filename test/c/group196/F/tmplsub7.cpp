enum E { E0, E1 }; namespace op { template <class X> typename X::type r(X a) { return 1; } int r(int a) { return a + 60; } }
int main() { int q = op::r(E1); return q; }
