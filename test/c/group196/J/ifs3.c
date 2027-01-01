#if 1 || 1 / 0
int a = 1;
#endif
#if 0 && 1 % 0
#else
int b = 1;
#endif
#if 1 ? 2 : 3 / 0
int c = 1;
#endif
#if 0 ? 2 / 0 : 3
int d = 1;
#endif
#if (0 && 1 / 0) + 1
int e = 1;
#endif
#if 'a' == 97 && L'b' == 98
int f = 1;
#endif
#if 1.0 
#endif
#if 1 + 2 % (3 - 3)
#endif
#if 1 || 2.0
#endif
#if 1 || "a"
#endif
#if 0 && (1
#endif
#if 1 : 2
#endif
int g(void) { return a + b + c + d + e + f; }
#if 4 / 0 || 1
#endif
#if 0xF.8p1
#endif
#if 1e3
#endif
