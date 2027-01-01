#include <cstdio>
#include "crlf1.h"
auto r = R"(a
b)";
#define F(a, ...) a + \
   sizeof(#__VA_ARGS__)
int main() { std::printf("%d %d %zu\n", CRLF_H, __LINE__, F(1, x,
 y)); for (const char *p = r; *p; ++p) std::printf("%d ", *p); return 0; }
