#define X 1
#pragma clang deprecated(X, "use Y")
#define Y X
int a = X, b = Y;
#ifdef X
#endif
#if defined X || defined(X)
#endif
#if X
#elif defined(X)
#endif
#include "pgwd3.h"
int c = X, d = Z;
#undef X
#define X 3
int e = X;
int main(void) { return 0; }
