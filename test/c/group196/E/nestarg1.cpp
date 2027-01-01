// an argument whose type is an instance of a member class template, named bare in its class, for a constructor of another class (1.6.219)
extern "C" int printf(const char *, ...);
template<bool, class T = void> struct E {}; template<class T> struct E<true, T> { typedef T type; };
template<class T> struct UP { typedef T *pointer; T *p; explicit UP(pointer q) : p(q) {} T *operator->() const { return p; } }; template<class T> struct U2 { T *p; template<bool D = true, class = typename E<D>::type> explicit U2(T *q) noexcept : p(q) {} T *operator->() const { return p; } };
struct Any { struct H { virtual ~H() {} virtual int sz() = 0; }; template<class T> struct HT : H { T t; HT(T v) : t(v) {} int sz() override { return sizeof(T) * 10 + t; } }; template<class T> struct Bx { T v; };
  static HT<int> *st(int t) { static HT<int> s(t); return &s; } HT<char> hc; UP<H> h; U2<H> k; UP<Bx<int>> b; Bx<int> bx{3}; Any(int t) : hc(2), h(st(t)), k(static_cast<HT<char> *>(&hc)), b(static_cast<Bx<int> *>(&bx)) {} int sz() { return h->sz() * 1000 + k->sz() + b->v; } };
int main() { Any a1(1); printf("%d\n", a1.sz()); }
