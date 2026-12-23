namespace std { inline namespace __1 {
namespace g { enum class K : unsigned char { cr, ep, ri, ext, none }; constexpr K get(int c) { return c == 1 ? K::ep : c == 2 ? K::ri : K::none; } }
namespace i { enum class K : unsigned char { cons, ext, none }; constexpr K get(int c) { return c == 3 ? K::cons : K::none; } }
class Br {
  using E = g::K; using I = i::K;
public:
  constexpr explicit Br(int c) : cp(c), prev(g::get(c)) { if (prev == E::ep) act = Rule::emoji; else if (prev == E::ri) act = Rule::reg; else if (i::get(c) == I::cons) act = Rule::indic; }
  constexpr int rule() const { return (int)act; }
  constexpr bool operator()(int n) { E next = g::get(n); bool r = ev(n, next); prev = next; return r; }
private:
  int cp; E prev;
  enum class Rule { none, indic, emoji, reg }; Rule act = Rule::none;
  enum class St { ep, ext }; St st = St::ep;
  constexpr bool ev(int, E next) { if (act != Rule::none) return false; if (prev == E::none) return true; if (next == E::ri) return true; return false; }
};
} }
extern "C" int printf(const char *, ...);
int main() { std::Br a(1), b(2), c(3), d(4); printf("%d %d %d %d %d\n", a.rule(), b.rule(), c.rule(), d.rule(), (int)d(2)); return 0; }
