// ... handed out of a function
#include <cstdio>
#include <string>
static const char *f(int n) { return std::to_string(n).c_str(); }
int main() { std::puts(f(5)); return 0; }
