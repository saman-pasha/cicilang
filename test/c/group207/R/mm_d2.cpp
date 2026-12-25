struct A { int a = 1; }; struct B { int b = 2; }; struct D : A, B { int d = 4; };
static D gd;
const int &r6 = static_cast<B &>(gd).b;
