#include <cstdio>
int f() { println("x"); return 0; }
static void println(const char *s) { std::puts(s); }
int main() { println("y"); return f(); }
