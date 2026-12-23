/* a prvalue cast to its own class is the prvalue: no move, and destroyed once (1.6.196) */
#include <stdlib.h>
extern "C" int printf(const char *, ...);
void *operator new(size_t n) { return malloc(n); }
void operator delete(void *p) noexcept { free(p); }
void operator delete(void *p, size_t) noexcept { free(p); }
struct R { int id; R(int i) : id(i) {} R(const R &o) : id(o.id) { printf("copy\n"); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; printf("move %d\n", id); } ~R() { printf("dtor %d\n", id); } };
struct G { int id; G(R &&x) : id(x.id) {} };
R get(int i) { return R(i); }
void f(R &&r) { printf("f %d\n", r.id); }
void c(const R &r) { printf("c %d\n", r.id); }
int main() {
  G *a = new G(get(1)); printf("got %d\n", a->id); delete a;
  G *b = new G(static_cast<R>(get(2))); printf("got %d\n", b->id); delete b;
  f(static_cast<R>(get(3))); printf("--\n");
  c(static_cast<R>(get(4))); printf("--\n");
  f((R)get(5)); printf("--\n");
  f(R(get(6))); printf("--\n");
  G g(static_cast<R>(get(7))); printf("got %d\n", g.id);
}
