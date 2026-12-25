#define A defined(B)
#define B 1
#if defined(A) || defined A
#endif
#define C defined(A)
#if C
#endif
int x;
