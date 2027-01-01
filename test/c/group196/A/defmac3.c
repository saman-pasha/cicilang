#define FOO 1
#define HAVE_FOO defined(FOO)
#define HF(x) (defined(FOO) && x)
#if HAVE_FOO
int a;
#endif
#if HF(1)
int b;
#endif
unsigned long c[] = { sizeof a, sizeof b };
