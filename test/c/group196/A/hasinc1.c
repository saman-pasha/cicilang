/* __has_include's and __has_embed's operands as clang reads them, each fault its own error (1.6.218) */
#if __has_include()
#endif
#if __has_include(foo)
#endif
#if __has_include("stdio.h"
#endif
#if __has_include "stdio.h"
#endif
#if __has_include(<stdio.h)
#endif
#if __has_include("")
#endif
#if __has_embed("emb1.txt" 1)
#endif
#if __has_embed(foo)
#endif
#define N <stdio.h>
#if __has_include(N) && __has_include_next(<stdio.h>) && !__has_include("emb9.txt")
int a = zz;
#endif
