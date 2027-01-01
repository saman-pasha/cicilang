namespace n { struct A { int j; }; struct D : A { int j; }; 
void h(A &a) { D k3 = a; } }
