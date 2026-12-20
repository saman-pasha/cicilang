#define S "ok"
#define T S
const char *a = T;
#undef S
#define S "\x100"
const char *b = T;
