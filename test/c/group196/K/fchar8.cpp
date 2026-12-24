#include <cstdio>
const char *p = u8"ab"; int f(char) { return 1; } int f(int) { return 2; }
#ifdef __cpp_char8_t
int k = 1;
#else
int k = 0;
#endif
int main() { int char8_t = 3; std::printf("%s %d %d %d\n", p, k, f(u8'a'), char8_t); }
