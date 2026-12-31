#include <cstddef>
struct A { int i; };
int main() { char s[8]; A *p = new(s) A; return p == nullptr; }
