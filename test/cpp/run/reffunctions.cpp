// A REFERENCE TO A FUNCTION BINDS A FUNCTION'S NAME, QUALIFIED TOO (1.6.135; [dcl.init.ref]/5.1): a declaration's and a call's
// argument, the program's own function, a namespace's and the library's
#include <cstdio>
#include <cstdlib>
void g(int k) { std::printf("g %d\n", k); }
namespace ns { struct S { int v; }; using T = S; T make(int k) { return T{k}; } int twice(int k) { return 2 * k; } }
int call(ns::S (&f)(int), int k) { return f(k).v; }
int ex(void (&f)(int)) { return &f == std::exit; }
int run(int (&f)(int), int k) { return f(k); }
int main() {
    void (&r)(int) = g;
    void (&e)(int) = std::exit;
    ns::S (&mr)(int) = ns::make;
    int (&tw)(int) = ns::twice;
    r(3);
    std::printf("%d %d %d\n", mr(4).v, &e == std::exit, tw(5));
    std::printf("%d %d %d %d\n", call(ns::make, 6), ex(std::exit), run(ns::twice, 7), run(tw, 8));
    return 0;
}
