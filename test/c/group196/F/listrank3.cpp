// ... and an lvalue binds no rvalue reference in braces either (1.6.214)
struct A { int v; }; struct D : A {}; int o(A &&); int o(D &&);
int main() { D d; return o({d}); }
int k(A &&); int k2() { A a; return k({a}); }
