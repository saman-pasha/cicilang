// the library's moves thrown away, which are written as casts (1.6.196)
#include <memory>
#include <string>
#include <utility>
struct A { int a; };
void f(std::unique_ptr<int> p, A a, std::string s, int i) {
  std::move(p);
  std::move(a);
  std::forward<int>(i);
  std::move(s);
  (void)std::move(i);
  std::move(i);
}
int main() { return 0; }
