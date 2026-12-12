// outalloc.cpp -- the program's own allocator through an out-parameter in C++ (1.6.128): a new-expression stored through
// `*out', the result a bool, the caller's pointer new memory where the result is true and nothing where it is false.
#include <cstdio>
struct T { int v; };
static bool make(T **out, int v) { if (v < 0) { *out = nullptr; return false; } *out = new T{v}; return true; }
int main() {
    T *t;
    if (!make(&t, 3)) return 1;
    std::printf("%d\n", t->v);
    delete t;
    T *u;
    if (make(&u, -1)) { delete u; return 2; }
    std::printf("none\n");
    return 0;
}
