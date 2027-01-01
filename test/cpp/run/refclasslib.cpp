#include <stdio.h>
#include <functional>
#include <memory>
#include <optional>
struct S { int v; };
template <class T> struct Box { T t; operator T &() { return t; } };
template <class T> struct Wrap : T { int extra = 1; };
int main() {
    S s{1};
    std::reference_wrapper<S> rw(s);
    S &a = rw; a.v++;
    Box<S> bx{{5}};
    S &b = bx; b.v++;
    Wrap<S> w; w.v = 7;
    S &c = w; c.v++;
    std::unique_ptr<S> up(new S{9});
    S &d = *up; d.v++;
    std::optional<S> op(S{11});
    S &e = *op; e.v++;
    S &f = op.value(); f.v++;
    printf("%d %d %d %d %d\n", s.v, bx.t.v, w.v, up->v, op->v);
    return 0;
}
