#include <type_traits>
template <class T> bool f() { return true; }
int main() { if (f<int>())
    return true;
  return std::is_same_v<int, int>; }
