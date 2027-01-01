// ... and the program's own class template deduces its own, a class with a constructor whose tag the read notes (1.6.218)
#include <vector>
#include <cstdio>
template <class R> struct holder { R v; template <class T> holder(T &&t) : v(t) {} int get() const { return v; } }; template <class R> holder(R &) -> holder<R>;
template <class T> struct agg { T a, b; }; template <class T> agg(T, T) -> agg<T>;
int main() { int x = 4; holder h(x); agg g{1, 2}; std::vector w{3, 4}; std::printf("%d %d %d\n", h.get(), g.b, w[1]); }
