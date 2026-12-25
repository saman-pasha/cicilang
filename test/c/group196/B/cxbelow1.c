constexpr int K1 = 4;
static constexpr int K2 = 4;
int g(void) { return 2; }
int f(void) { constexpr int K = 4; return K; }
int f1(void) { static constexpr int K = 4; return 2; }
int f2(void) { const constexpr unsigned K = 4; return K; }
static foo int a1; extern foo struct S a2; typedef foo const char *T1; T1 a3;
int f3(void) { return h; }
