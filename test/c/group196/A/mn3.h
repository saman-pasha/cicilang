#define M 300
static signed char f(void) { signed char c = M; return c; }
#undef M
#define M 2
static int g(void) { return M; }
