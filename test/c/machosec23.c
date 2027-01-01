/* C23's form of a Darwin target's section that Mach-O refuses, at each declaration that writes it (1.6.173), for the driver
   gate */
[[gnu::section("x")]] int a1 = 1;
[[gnu::section("y")]] int a2 = 2;
[[__gnu__::__section__("__DATA,__ok")]] int a3 = 3;
int f(int a) { int b[2]; b[3] = a; return b[0] + a1 + a2 + a3; }
int g(int a) { if (a) return 1; }
