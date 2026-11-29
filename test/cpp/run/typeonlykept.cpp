// The names that the rule of a name that names no type where only a type can stand keeps (1.6.64): a template
// parameter after new and in a named cast, a local class and its alias, a block typedef, a global class and its alias
#include <stdio.h>
template <class T> T *make(T v) { T *p = new T(v); return p; }
template <class T> long widen(T v) { return static_cast<long>(static_cast<T>(v)); }
struct G { int g; };
int main() {
    struct L { int a; };
    using LA = L;
    typedef int I;
    I *q = new I(4);
    LA *l = new LA{5};
    G *gp = new G{6};
    using GA = G;
    GA ga = *gp;
    int *m = make(7);
    printf("%d %d %d %d %ld %d\n", *q, l->a, ga.g, *m, widen<char>(65), static_cast<I>(2.5));
    delete q; delete l; delete gp; delete m;
    return 0;
}
