struct Tr { int id; Tr(int i = 0) : id(i) { } Tr(const Tr &o) : id(o.id + 100) { } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; } ~Tr() { } };
namespace std { template <class T> struct rr { typedef T type; }; template <class T> struct rr<T &> { typedef T type; }; template <class T> constexpr typename rr<T>::type &&move(T &&t) noexcept { return static_cast<typename rr<T>::type &&>(t); } }
Tr &&w(Tr &a, Tr &b, bool c) { return c ? std::move(a) : std::move(b); } Tr &&w2(Tr &a, Tr &b, bool c) { return (c = 0, std::move(b)); } 
int main() { Tr c(1), d(2); Tr &&q = w(c, d, true); Tr &&r = w2(c, d, true); return (&q != &c) + (&r != &d); }
