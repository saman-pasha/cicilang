#include <cstdio>
#include <cstdlib>
#include <new>
#include <stdexcept>
struct bad { int k; bad() : k(1) { if (std::rand() < 0) throw std::runtime_error("x"); } }; struct two { int a; own char *s = nullptr; };
static int h() { own int *p = new (std::nothrow) int(3); bad *b = new (std::nothrow) bad; int r = p ? *p : 0; delete b; delete p; return r; }
int main() { return h() - 3; }
