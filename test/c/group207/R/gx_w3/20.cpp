namespace n { struct A { int j; }; struct B { int *z; }; enum class E { q };
void h(A &a, E e) { B &rb = a; B &re = e; const B &cb = a; B &&xb = a; int &ri = a; } }
