union A { int a; } u1; union B { int a; } u3;
union { int a; } w1; union { int a; float f; } w3;
void j(void) { u1 = u3; }
void k(void) { w1 = w3; }
union A f(void) { return u3; }
void g(union A x); void h(void) { g(u3); union A z = u3; }
int main(void) { return 0; }
