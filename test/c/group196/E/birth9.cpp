extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("make %d\n", id); } R(const R &o) : id(o.id + 10) { printf("copy %d\n", id); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; printf("move %d\n", id); } ~R() { printf("dtor %d\n", id); } };
template <class T> struct Lf { T v; template <class U> Lf(U &&u) : v(static_cast<U &&>(u)) {} };
template <class A> Lf<R> *mk(A &&a) { return new Lf<R>(static_cast<R>(static_cast<A &&>(a))); }
template <class A> Lf<R> *mk2(A &&a) { return new Lf<R>(R(static_cast<A &&>(a))); }
template <class... A> Lf<R> *mk3(A &&...a) { return new Lf<R>(static_cast<R>(static_cast<A &&>(a))...); }
Lf<R> *mk4(R &&a) { return new Lf<R>(static_cast<R>(static_cast<R &&>(a))); }
Lf<R> *mk5(R &a) { return new Lf<R>(static_cast<R>(a)); }
template <class F> void go(F f) { R q(4); auto p = f(static_cast<R &&>(q)); printf("got %d\n", p->v.id); delete p; printf("--\n"); }
int main() { go([](R &&q) { return mk(static_cast<R &&>(q)); }); go([](R &&q) { return mk2(static_cast<R &&>(q)); }); go([](R &&q) { return mk3(static_cast<R &&>(q)); }); go([](R &&q) { return mk4(static_cast<R &&>(q)); }); go([](R &&q) { return mk5(q); }); }
