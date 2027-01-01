#define E(x)
#define S(x) #x
E(\u12) int z;
E(\u) int w;
E(\U0001234 \u00e9 \uD800) int v;
E(a\u12b "\u12" '\u1') int u;
#if 0
\u12
#endif
int main(void) { return 0; }
