struct A { int a = 1; }; struct B { int b = 2; int *o; }; struct D : A, B { int d = 4; };
static D gd;
B *v4 = reinterpret_cast<B *>(&gd);
