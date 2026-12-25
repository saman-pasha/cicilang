/* C23'S AUTO NAMED IN ITS OWN INITIALIZER (1.6.219) */
auto g = sizeof(g);
auto h = h;
auto h2 = 1, h3 = sizeof(h3);
int f(void) { auto s = sizeof(s); return 1; }
int f1(void) { auto s = 1 + sizeof(s); return 1; }
int f2(void) { auto s = s; return 1; }
int f3(void) { auto s = 3 + s; return 1; }
int f4(void) { const auto s = sizeof(s); return 1; }
int f5(void) { auto a = 1, s = sizeof(s); return 1; }
int f6(void) { { auto s = 2; (void) s; } auto k = sizeof(s); return 1; }
int f7(void) { int s = 2; { auto s = sizeof(s); } return s; }
