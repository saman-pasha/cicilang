struct I { int op; int arg = 0; }; template <int N> struct P { I code[N]; }; template <class... J> P(J...) -> P<sizeof...(J)>;
constexpr P f{I{1, 5}, I{2}};
static_assert(f.code[0].op == 1);
static_assert(f.code[1].op == 2);
static_assert(sizeof(f) == 16);
constexpr P<2> h{I{1, 5}, I{2}};
static_assert(h.code[0].op == 1);
int main() {}
