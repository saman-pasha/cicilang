#include <memory>
#include <vector>
struct N { N() = delete; N(int) {} };
struct M { N n; };
template <class T> struct W { std::unique_ptr<T> p = std::make_unique<T>(); };
template <class T> void mk() { std::vector<T> v; v.resize(2); }
int main() {
  mk<N>();
  return 0;
}
