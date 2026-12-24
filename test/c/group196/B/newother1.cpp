/* a prvalue of another class given to a new-expression goes to the class's constructor (1.6.196) */
#include <stdlib.h>
void *operator new(size_t n) { return malloc(n); }
void operator delete(void *p) noexcept { free(p); }
void operator delete(void *p, size_t) noexcept { free(p); }
#include <utility>
#include <type_traits>
extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("make %d\n", id); } R(const R &o) : id(o.id) { printf("copy\n"); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; printf("move %d\n", id); } ~R() { printf("dtor %d\n", id); } };
struct G { R r; G(R &&x) : r(std::move(x)) {} };
struct G2 { R r; template <class U> G2(U &&x) : r(std::forward<U>(x)) {} };
R get(int i) { return R(i); }
template <class A> G *mk(A &&a) { return new G(static_cast<std::decay_t<A>>(std::forward<A>(a))); }
template <class A> G2 *mk2(A &&a) { return new G2(static_cast<std::decay_t<A>>(std::forward<A>(a))); }
int main() { G *g = mk(get(1)); printf("got %d\n", g->r.id); delete g; G2 *h = mk2(get(2)); printf("got %d\n", h->r.id); delete h; G2 *k = new G2(static_cast<R>(get(3))); printf("got %d\n", k->r.id); delete k; }
