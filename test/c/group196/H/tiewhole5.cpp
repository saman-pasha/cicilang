// an object whose tied member dangles, destroyed
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct buf { own char *d; char *e tie d; ~buf() { free(d); } };
int main() { buf b = {strdup("a"), nullptr}; b.e = b.d; puts(b.e); free(b.d); b.d = strdup("b"); puts(b.d); return 0; }
