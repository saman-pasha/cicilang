extern "C" int printf(const char *, ...);
namespace std { template <class T> void swap(T &a, T &b) { T t = a; a = b; b = t; } }
template <class T> class Ring { T b; int n; public:
  explicit Ring(int c) : b(c), n(c) {} 
  Ring &operator=(Ring o) { swap(*this, o); return *this; } friend void swap(Ring &a, Ring &b) { std::swap(a.b, b.b); std::swap(a.n, b.n); } int size() const { return n; } ~Ring() { printf("~%d ", n); } Ring(const Ring &) = default; };
int main() { Ring<int> r(3), q(4); r = q; printf("%d %d|\n", r.size(), q.size()); r = q; printf("%d|\n", r.size()); swap(r, q); }
