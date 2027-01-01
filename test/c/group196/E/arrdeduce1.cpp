extern "C" int printf(const char *, ...);
#include <algorithm>
#include <functional>
#include <string>
#include <vector>
template <class T> int same(const T &a, const T &b) { return sizeof(T) + (&a == &b); }
template <class T> int expl(const T &a) { return sizeof(T); }
template <class T> int over(const T &) { return 1; }
template <class T> int over(T *) { return 2; }
template <class T> int part(const T &) { return 1; }
template <class T, unsigned N> int part(const T (&)[N]) { return 10 + N; }
struct Out { int n; template <class T> Out &operator<<(const T &t) { n += sizeof(T); return *this; } };
template <class T> struct Name { static int get() { return sizeof(T); } };
template <class T, unsigned N> struct Name<T[N]> { static int get() { return 100 + N; } };
template <class T> int name(const T &) { return sizeof(T); }
template <class T> int n2(const T &) { return Name<T>::get(); }
int main() {
  const int ca[4] = {1}; int ar[3] = {1}; printf("%d %d %d %d\n", name(ar), n2(ar), name(ca), n2(ca));
  std::vector<std::string> v{"a", "bc", "bc", "d"};
  printf("%d\n", (int)(std::find(v.begin(), v.end(), "bc") - v.begin()));
  printf("%d\n", (int)std::count(v.begin(), v.end(), "bc"));
  std::replace(v.begin(), v.end(), std::string("bc"), std::string("e"));
  std::fill(v.begin(), v.begin() + 1, "zz");
  printf("%s %s\n", v[0].c_str(), v[1].c_str());
  v.erase(std::remove(v.begin(), v.end(), "e"), v.end()); printf("%d\n", (int)v.size());
  printf("%s\n", std::max("ab", "cd") > std::string("aa") ? "yes" : "no");
  int a[3] = {1, 2, 3}, b[3] = {}; int m[2][3] = {{1}};
  printf("%d %d %d\n", same(a, b), same("ab", "cd"), same(a, a));
  printf("%d %d %d\n", expl<const char *>("abcdefghijk"), expl("abcdefghijk"), expl(m));
  printf("%d %d %d %d\n", over(a), over("a"), part(a), part(m));
  Out o{0}; o << "abc" << a << 1; printf("%d\n", o.n);
  std::equal_to<> eq; printf("%d\n", (int)eq(v[0], "zz"));
}
