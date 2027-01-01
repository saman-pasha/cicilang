// BRACED CASTS OF A SCALAR TYPE IN CONSTANT EXPRESSIONS (1.6.83; 1.6.79's copy YA31): an enumerator's value, a static
// assertion, a bit-field's width, an array's bound, a case label and a template's argument, each folded through the
// narrowing check's mark
#include <cstdio>
enum E { A = int{5}, B = long{6} };
static_assert(long{2} == 2, "two");
struct Bits { unsigned f : int{3}; };
template <int N> int at() { return N; }
int main() { int a[int{3}] = {1, 2, 3}; int x = 2; switch (x) { case int{2}: std::printf("two "); break; default: break; } std::printf("%d %d %zu %d %d\n", A, B, sizeof a / sizeof a[0], at<int{7}>(), (int)sizeof(Bits)); return 0; }
