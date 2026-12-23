#define CAT_(a, b) a ## b
#define CAT(a, b) CAT_(a, b)
int CAT(g_, NAME)[K] = { [K - 1] = K * 10 };
int NAME(void) { return K; }
#undef CAT
#undef CAT_
