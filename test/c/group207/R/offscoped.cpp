// the member of an offsetof is no use of a name: a scoped enumeration's enumerator, a later object and a later function of its name (1.6.208)
#include <cstddef>
#include <cstdio>
struct In { int p, q; };
struct Hold { char x; int b; short y; In in[3]; };
enum class Small : unsigned char { a, b };
int main() {
  std::printf("%zu %zu %zu %zu\n", offsetof(Hold, b), offsetof(Hold, y), offsetof(Hold, in[2].q), __builtin_offsetof(In, q));
  return static_cast<int>(Small::b) - 1;
}
int y = 4;
int q(int in) { return in + y; }
