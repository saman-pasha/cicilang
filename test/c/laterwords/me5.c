#define S 0x1ffffffffffffffff
long long a = S;
#undef S
#define S 1
long long b = S;
#define T 1
int c = T;
#undef T
#define T 18446744073709551615
unsigned long long d = T;
