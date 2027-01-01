const char *c = "a \ b";
const char *d = "a \	b";
#define E(x)
E(\u12) int z;
E(\u) int w;
int main(void) { return c[0] + d[0]; }
