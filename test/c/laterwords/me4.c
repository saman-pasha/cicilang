#define S(x) "\x100" x
const char *a = S("");
#undef S
#define S(x) x
const char *b = S("");
