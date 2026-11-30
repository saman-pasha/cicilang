// what the rules of a null pointer for no pointer keep: a bool directly initialized, NULL for an integer, a null pointer
// object, equality with zero and with a pointer (1.6.74)
#include <cstddef>
#include <cstdio>
int main() {
  int x = NULL;
  bool b(nullptr);
  bool d{nullptr};
  std::nullptr_t z = nullptr;
  int *p = z;
  long a[2] = {1, 0};
  std::printf("%d %d %d %d %d %d %ld\n", x, (int)b, (int)d, p == nullptr, nullptr == 0, (int)(p != nullptr), a[1]);
  return 0;
}
