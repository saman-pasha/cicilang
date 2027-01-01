struct A { A(int); struct N { static int q; int g(); }; union { int u; struct { int w; }; }; enum { e1 }; };
int A::q = 2;
int A::g() { return 1; }
int A::N::q = 3; int A::N::g() { return 1; }
int main() {}
