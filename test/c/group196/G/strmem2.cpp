#include <cstdio>
struct M { int a; M(int k = 0) : a(k) {} }; struct U { M m; char s[6] = "ab"; char t[4]; U() : t("cd") {} U(int) : s("xyz"), t{"q"} {} };
int main() { U u, v(1); std::printf("%s %s %s %s\n", u.s, u.t, v.s, v.t); return 0; }
