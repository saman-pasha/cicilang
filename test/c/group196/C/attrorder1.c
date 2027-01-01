__attribute__((cold))
int a __attribute__((section(1)));
int
 b __attribute__((noinline)),
 c __attribute__((alias(1)));
