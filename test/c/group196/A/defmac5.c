#define D defined(FOO)
#if D
#endif
#define E defined
#if E(D)
#endif
