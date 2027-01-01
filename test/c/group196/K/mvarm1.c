__attribute__((target_version("default"))) int f0(void) { return 1; }
__attribute__((target_version("sve"))) int f0(void) { return 2; }
__attribute__((target_version("sve2+bf16"))) int f0(void) { return 2; }
int g0(void) { return f0(); }
__attribute__((target_clones("sve+bf16","default","sve2"))) int f(void) { return 1; }
__attribute__((target_clones("sve+bf16;priority=1","default","sve2"))) static int k(void) { return 1; }
int g(void) { return f() + k(); }
__attribute__((target_version("sve"))) static int m(void) { return 1; }
static int m(void) { return 1; }
int g2(void) { return m(); }
