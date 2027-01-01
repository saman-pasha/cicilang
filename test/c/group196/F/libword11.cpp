#include <memory>
struct A {
  A();
  A(int) = delete;
  A(const char *) = delete;
};
int main() {
  auto p = std::make_unique<A>(1);
  auto q = std::make_unique<A>("x");
  return 0;
}
