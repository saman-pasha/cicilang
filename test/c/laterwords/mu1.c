#define S "\x100"
const char *a = "x";
#undef S
const char *S = "y";
int main(void) { return 0; }
