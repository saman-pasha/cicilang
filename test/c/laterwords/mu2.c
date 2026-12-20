#define S "ok"
#undef S
const char *S = "y";
#define S "\x100"
const char *a = "z";
int main(void) { return 0; }
