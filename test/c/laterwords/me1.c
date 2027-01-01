#define S "\x100"
const char *a = S;
#undef S
#define S "ok"
const char *b = S;
