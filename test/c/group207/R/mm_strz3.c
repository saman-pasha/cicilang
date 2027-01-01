#define S(x) #x
#define ID(x) x
#define J(a, b) #a " " #b
#define V(...) #__VA_ARGS__
const char *a = ID(S(\x));
const char *b = J(\q, \y);
const char *c = V(\z, 1);
const char *d = S('\x') S("\q");
const char *e = S(\u12);
int f(void) { return sizeof S(\x41\) + sizeof(S(\\)); }
