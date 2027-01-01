#define S(x) #x
const char *a = S(\n);
const char *b = S(a\);
const char *c = S("a\n");
const char *d = S('\x');
int main(void) { return a[0] + b[0] + c[0] + d[0]; }
