// constant aggregates whose items are braced temporaries (1.6.214)
struct I { int op; int arg = 0; }; struct P2 { I code[2]; };
constexpr P2 b{I{1, 5}, I{2}};
static_assert(b.code[0].op);
static_assert(b.code[0].op + 1);
static_assert(b.code[0].op == 1);
static_assert(1 == b.code[0].op);
static_assert((bool) (b.code[0].op == 1));
constexpr bool q = b.code[0].op == 1;
constexpr P2 c{{{1, 5}, {2}}}; static_assert(c.code[1].op == 2);
int main() { return 0; }
