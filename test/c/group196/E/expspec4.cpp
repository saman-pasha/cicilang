extern "C" int printf(const char *, ...);
#include <functional>
#include <string>
#include <unordered_map>
struct Key { int a; bool operator==(const Key &o) const { return a == o.a; } };
namespace std { template <> struct hash<Key> { size_t operator()(const Key &k) const noexcept; }; }
size_t std::hash<Key>::operator()(const Key &k) const noexcept { return k.a * 7; }
namespace app {
  template <class T> struct Conv { static std::string str(const T &); };
  template <> struct Conv<int> { static std::string str(const int &); std::string pre; Conv(std::string p); std::string of(int, const char *sep = "-") const; };
  std::string Conv<int>::str(const int &v) { return "i" + std::to_string(v); }
  template <class T> std::string Conv<T>::str(const T &) { return "gen"; }
  template <> std::string Conv<double>::str(const double &d) { return "d" + std::to_string((int)d); }
  template <int N> struct F { static int v() { return N * F<N - 1>::v(); } };
  template <> int F<0>::v() { return 1; }
  template <class A, class B> struct Pair { A a; B b; int sum() const { return -1; } };
  template <> int Pair<int, long>::sum() const { return a + (int)b; }
}
app::Conv<int>::Conv(std::string p) : pre(std::move(p)) {}
std::string app::Conv<int>::of(int v, const char *sep) const { return pre + sep + std::to_string(v); }
struct Base { virtual int f() { return 0; } virtual ~Base() {} };
template <class T> struct D : Base { int f() override { return 1; } };
template <> int D<int>::f() { return 2; }
template <> struct D<char> : Base { int f() override; ~D(); };
int D<char>::f() { return 3; }
D<char>::~D() { printf("~D<char> "); }
template <class T> T zero() { return T(); }
template <> std::string zero() { return "zero"; }
template <> const char *zero<const char *>() { return "cz"; }
int main() {
  std::unordered_map<Key, int> m; m[{3}] = 4; printf("%d %zu\n", m[{3}], std::hash<Key>()(Key{2}));
  printf("%s %s %s\n", app::Conv<int>::str(4).c_str(), app::Conv<char>::str('a').c_str(), app::Conv<double>::str(2.5).c_str());
  app::Conv<int> c("p"); printf("%s %s\n", c.of(3).c_str(), c.of(4, "+").c_str());
  printf("%d %d %d\n", app::F<4>::v(), app::Pair<int, long>{1, 2}.sum(), app::Pair<int, int>{1, 2}.sum());
  D<int> i; D<long> l; D<char> h; Base *b[] = {&i, &l, &h}; for (auto p : b) printf("%d ", p->f()); printf("\n");
  printf("%s %s %d\n", zero<std::string>().c_str(), zero<const char *>(), zero<int>());
}
