#include <memory>
#include <mutex>
#include <vector>
void f(std::unique_ptr<int> p);
int main() {
  std::unique_ptr<int> a(new int(3));
  std::unique_ptr<int> b = a;
  std::mutex m;
  std::mutex n = m;
  b = a;
  f(a);
  std::vector<std::unique_ptr<int>> v;
  v.push_back(a);
}
