// Names that a header declares too, before a namespace of the program or after it, are the header's outside it (1.6.214).
#include <cstdio>
namespace n { int puts(int); struct FILE { int a; }; int abs(int); }
int one(FILE *f) { return f ? puts("one") >= 0 : 0; }
#include <cstdlib>
int two(int a) { return abs(a); }
int main() { printf("%d\n", one(stdout) + two(-8)); return 0; }
