#include <cstdio>
#include <memory>
namespace n1 {
struct W : std::enable_shared_from_this<W> { int n=3; int g(){ return [self=shared_from_this()]{ return self->n; }(); } int h() { auto w = weak_from_this(); return [w = weak_from_this(), this]{ return w.lock()->n + n; }(); } };
int go(){ auto w=std::make_shared<W>(); return w->g() * 10 + w->h(); }
}
namespace n2 {
template <class T> struct B { int k = 4; int f() { return k; } T t() { return T(2); } static int s() { return 5; } };
struct D : B<int> { int m = 1; int f2() { return m; } int g() { return [a = f(), b = t(), c = f2(), d = s(), e = k, h = m]{ return a + b * 10 + c * 100 + d * 1000 + e + h; }() % 251; } };
int go() { D d; return d.g(); }
}
namespace n3 {
struct W : std::enable_shared_from_this<W> { int n=3; int g(){ auto s = shared_from_this(); return s->n; } };
int go(){ auto w=std::make_shared<W>(); return w->g(); }
}
namespace n4 {
struct W : std::enable_shared_from_this<W> { int n=3; int g(){ auto l = [self=shared_from_this()]{ return self->n; }; return l(); } };
int go(){ auto w=std::make_shared<W>(); return w->g(); }
}
namespace n5 {
struct W : std::enable_shared_from_this<W> { int n=3; int g(){ auto l = [this]{ return shared_from_this()->n; }; return l(); } };
int go(){ auto w=std::make_shared<W>(); return w->g(); }
}
namespace n6 {
struct W : std::enable_shared_from_this<W> { int n=3; int g(){ auto l = [self = this->shared_from_this()]{ return self->n; }; return l(); } };
int go(){ auto w=std::make_shared<W>(); return w->g(); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
}
