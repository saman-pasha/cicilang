#define S "ok"
const char *a = S;
#undef S
#define S "\x100"
const char *b = S;
