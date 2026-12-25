// a function defined in a lambda's body (1.6.214)
void f_1() { auto l_1 = [](int n_1) { int f2_1() { return 1; } return n_1; }; }
int z_1 = zz;
void f_2() { auto l_2 = [](int n_2) { return n_2; }; int f2_2() { return 1; } l_2(1); }
int z_2 = zz;
void g_3(int); void f_3() { g_3([](int n_3) { int f2_3() { return 1; } return n_3; }(1)); { int f3_3(int) { return 2; } } struct L_3 { int m_3() { return 1; } }; }
int z_3 = zz;
