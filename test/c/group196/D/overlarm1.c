// an overloaded name in a conditional's arm (1.6.196)
#define OV __attribute__((overloadable))
OV long h(long);
OV int h(int x) { return x > 3 ? h((long)x) : 1; }
OV long h(long a) { return a + 5; }
int main(void) { return h(2) + h(4); }
