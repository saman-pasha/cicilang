#include <cstring>
#include <cmath>
constexpr int n = strlen("abc");
constexpr int k = strcmp("a", "b") < 0;
constexpr unsigned long m = std::strlen("abc");
const int z = strlen("abc"); int y[z];
static_assert(strlen("abc") == 3);
enum { E = strlen("ab") };
template <int N> struct T { }; T<strlen("ab")> t;
int main() { switch (3) { case strlen("abc"): return 0; } return 0; }
