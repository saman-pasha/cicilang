// NULL as an operand of a constant that the read folds (1.6.214)
#include <cstddef>
enum E { a = NULL, b };
int arr[NULL + 1];
static_assert(NULL == 0, "x");
int bf(int x) { switch (x) { case NULL: return 1; } int loc[NULL + 2]; return sizeof(loc) + (NULL ? 1 : 2); }
constexpr int ci = NULL;
constexpr int cj = NULL + 1;
struct T { int q : NULL + 3;
  static constexpr int k = NULL * 2; };
template <int N> int nt() { return N; }
int main() { return nt<NULL>() + bf(1); }
