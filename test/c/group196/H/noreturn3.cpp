// a library header's function whose body returns never, in C++
#include <cstdio>
#include <cstdlib>
#include <h7lib.h>
int main(int argc, char **) { char *p = static_cast<char *>(std::malloc(4)); if (!p) return 1; p[0] = 'a'; std::printf("%c\n", p[0]); if (argc < 50) { std::free(p); h7_die(3); } std::free(p); return 0; }
