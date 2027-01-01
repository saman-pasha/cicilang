// a class's constant that converts to an integer: a bound, an enumerator, a case
struct N { constexpr operator int() const { return 2; } }; constexpr N cn;
int a9[cn];
static_assert(sizeof a9 == 8);
enum E { A = cn };
int f(int x) { int b[cn]; switch (x) { case cn: return 1; } return sizeof b; }
int main() { return f(2) + f(3) - 9 + A - 2; }
