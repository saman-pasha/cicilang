#define S(x) #x
#define T(x) S(x)
const char *a = S(\x);
const char *b = T(\x);
const char *c = S(\q);
const char *d = S(\777);
int main(void) { return a[0] + b[0]; }
