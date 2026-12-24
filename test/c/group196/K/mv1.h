__attribute__((target("default"))) int hd(int a);
__attribute__((target("sse2"))) int hd(int a);
static int user(int a) { return hd(a); }
