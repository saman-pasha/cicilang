#define F(x) defined(x)
#if F(FOO)
#endif
#define D (defined(FOO) || defined(BAR))
#if D || F(X)
#elif D
#endif
#if 0
#elif D
#endif
#define T D
#if !T && 1
#endif
#if 1 || D
#endif
#define DD defined FOO
#if 1
# if DD
# endif
#endif
