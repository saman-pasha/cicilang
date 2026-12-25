struct A { int a; }; struct B { int b = 2; int *o; }; struct D : A, B { int d; };
void f(D &r) { int x = 1; static_cast<B &>(r).o = &x; }
int main() { return 0; }
