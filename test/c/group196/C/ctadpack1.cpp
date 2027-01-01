extern "C" int printf(const char *, ...);
struct I { int op; int arg = 0; }; template <int N> struct P { I code[N]; }; template <class... J> P(J...) -> P<sizeof...(J)>;
constexpr P f{I{1, 5}, I{2}}; P g{I{1, 5}, I{2}}; constexpr P<2> h{I{1, 5}, I{2}};
int main() { printf("%d %d %d %d\n", f.code[0].op, f.code[0].arg, f.code[1].op, f.code[1].arg);  printf("%d %d %d %d\n", g.code[0].op, g.code[0].arg, g.code[1].op, g.code[1].arg);  printf("%d %d %d %d\n", h.code[0].op, h.code[0].arg, h.code[1].op, h.code[1].arg); }
