#include <cstdio>
struct E { E() {} ~E() {} int k = 1; const char *p = "x"; };
const char *f() { E e; { char s[4] = "ab"; E e2; e2.p = s; e = e2; } return e.p; }
int main() { std::printf("%s\n", f()); return 0; }
