#define S "\777"
const char *s = S;
#undef S
#define S "ok"
const char *t = S;
int main(void) { return 0; }
