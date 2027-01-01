namespace n { struct A { int j; }; struct B { int *z; B(int, int); };
void h(A &a) { B &rb = a; } }
