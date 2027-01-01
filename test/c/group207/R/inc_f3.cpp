#include <vector>
#include <cstdio>
struct Os { int n = 0; Os &operator<<(int k) { n += k; return *this; } };
class Char; class Two;
template <class T> class Vec {
 public:
  void *p = nullptr;
  Vec<T> *next = nullptr;
  Vec() {}
  int len() const { return p ? 1 : 2; }
  friend Os &operator<<(Os &o, const Vec<T> &v) {
    if (v.p) { const std::vector<T> &e = *(std::vector<T> *)v.p; for (size_t i = 0; i < e.size(); i++) o << e[i]; }
    return o;
  }
  friend bool operator==(const Vec<T> &a, const Vec<T> &b) { return a.len() == b.len(); }
  friend int weight(const Vec<T> &a) { return a.len() + twice(a); }
  friend int twice(const Vec<T> &a) { return a.len() * 2; }
};
class Req { public: Vec<Char> all(); int k = 3; Vec<Two> *two; };
int main() {
  Os o; Req r; o << r.k; Vec<Two> a, b;
  printf("%d %d %d\n", o.n, a == b, weight(a));
  std::vector<int> x{1, 2}; Vec<int> i; i.p = &x; o << i;
  printf("%d\n", o.n);
}
