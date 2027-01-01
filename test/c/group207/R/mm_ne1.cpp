#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
struct A { int v; }; bool operator==(const A &, const A &); struct B { int v; bool operator==(const B &) const; };
template <class T> struct V { T t; }; template <class T> bool operator==(const V<T> &, const V<T> &);
int main() { A a, b; B c, d; V<int> e, f; std::string s = "a"; std::vector<int> v; std::map<int, int> m; std::unique_ptr<int> p; std::optional<int> o;
  (void)(a != b);
  (void)(c != d);
  (void)(e != f);
  return (s != "b") + (v != v) + (m != m) + (p != nullptr) + (o != 3) + (s != s) + (m.begin() != m.end()) + (v.begin() != v.end()); }
