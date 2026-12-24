// a constant that a lambda reads with no capture keeps its type (1.6.214)
extern "C" int printf(const char *, ...);
enum class E { a, b, c }; enum O { p, q }; int o(E) { return 1; } int o(O) { return 2; } int o(int) { return 3; } int o(long) { return 4; } int o(char) { return 5; } int o(double) { return 6; } int o(unsigned) { return 7; }
int main() { const E ce = E::b; const O co = q; constexpr long cl = 5; const char cc = 'x'; constexpr double cd = 1.5; const unsigned cu = 3; constexpr E xe = E::c; auto a = [] { return o(ce) * 10 + o(co); }; auto b = [&] { return o(ce) * 10 + o(co); }; auto c = [] { return o(cl) * 100 + o(cc) * 10 + o(cu); }; auto d = [=] { return o(cl) * 1000 + o(cc) * 100 + o(cd) * 10 + o(xe); };
  printf("%d %d %d %d %zu\n", a(), b(), c(), d(), sizeof a); auto e = [] { return sizeof(cc) * 10 + sizeof(+cl); }; printf("%d\n", (int) e()); }
