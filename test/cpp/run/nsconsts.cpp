// A NAMESPACE'S CONSTANT IN A CONSTANT EXPRESSION (1.6.84): a case label, a GNU case range's bounds and an enumerator's value,
// a constexpr, a const and an enumerator of a namespace and of a nested one, beside a global and another namespace of one
// name -- `case n::lo:' was `case value is not a constant expression' and `enum { X = n::hi };' no constant
#include <cstdio>
constexpr int lo = 9;
namespace n { constexpr int lo = 1, hi = 3; const int k = 4; enum { e = 5 }; namespace m { constexpr long z = 7; } }
namespace o { constexpr int lo = 2; }
enum { X = n::lo, Y = o::lo, Z = lo, W = n::hi + n::k };
int pick(long v) {
  switch (v) {
  case n::lo: return 10;
  case o::lo: return 20;
  case n::k: return 40;
  case n::e: return 50;
  case n::m::z: return 70;
  case lo: return 90;
  default: return 0;
  }
}
int range(int v) { switch (v) { case n::lo ... n::hi: return 1; case n::k ... n::e: return 2; default: return 0; } }
int main() {
  int a[n::hi] = {};
  std::printf("%d %d %d %d %zu\n", X, Y, Z, W, sizeof a / sizeof a[0]);
  std::printf("%d %d %d %d %d %d %d\n", pick(1), pick(2), pick(4), pick(5), pick(7), pick(9), pick(3));
  std::printf("%d %d %d\n", range(2), range(5), range(6));
  return 0;
}
