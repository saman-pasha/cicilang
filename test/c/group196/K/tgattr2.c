__attribute__((target("foo"))) int k(int x) { return x; }

__attribute__((target("arch=nosuch"))) int m(int x) { return x; }
__attribute__((target("avx2"))) int f(int x) { return x; }
