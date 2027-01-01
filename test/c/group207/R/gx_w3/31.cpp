struct B_2 { struct A_2 a_2; int f() { return a_2.k_2; } };
struct A_2 { int k_2; };
int g(B_2 *p) { return p->a_2.k_2; }
