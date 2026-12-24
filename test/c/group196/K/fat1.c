/* two -arch flags: each architecture's words, x86-64's then arm64's */
int g(char c) { return c = 300; }
#ifdef __arm64__
#warning arm64
#endif
#ifdef __x86_64__
#warning x86-64
#endif
