__attribute__((pure)) int y;
int __attribute__((const)) z;
static __attribute__((pure)) int w = 3;
int main(void) { return y + z + w; }
