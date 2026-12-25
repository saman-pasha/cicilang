#include <cstdio>
#include <cstdlib>
#include <new>
#include <stdexcept>
struct bad { int k; bad() : k(1) { if (std::rand() < 0) throw std::runtime_error("x"); } }; struct two { int a; own char *s = nullptr; };
int main() { own two *t = new two{7}; t->s = (char *)calloc(2, 1); t->s = nullptr; delete t; return 0; }
