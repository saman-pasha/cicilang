#define M undeclared_one
static int f(void) { return M; }
#undef M
#define M 2
static int g(void) { return M; }
