struct B_2 { struct A_2 *a_2; static struct A_2 s; struct A_3 f(); };
struct A_2 { int k_2; }; A_2 B_2::s; struct A_3 { }; A_3 B_2::f() { return A_3(); }
