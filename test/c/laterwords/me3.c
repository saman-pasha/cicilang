#define S "\q"
const char *a = S;
#undef S
#define S "ok"
const char *b = S;
const char *c = S;
