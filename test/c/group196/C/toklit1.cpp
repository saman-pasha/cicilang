// 1.6.214: a struct with default member initializers assigned to a member through this, which holds a borrow that the member function carries
extern "C" int printf(const char *, ...);
struct Tok { char k = 'e'; const char *b = nullptr; int n = 0; };
struct Cur { const char *b; int n; Cur() : b("start"), n(5) {} };
class Lexer { const char *p_; Tok t_; Cur c_;
public: explicit Lexer(const char *s) : p_(s) { next(); }
  void next() { while (*p_ == ' ') ++p_; const char *s = p_; if (!*p_) { t_ = {}; return; } while (*p_ && *p_ != ' ') ++p_; if (p_ - s > 2) t_ = {.k = 'w', .b = s, .n = int(p_ - s)}; else t_ = Tok{'s', s, int(p_ - s)}; }
  void reset() { t_ = Tok{}; c_ = Cur(); } const Tok &peek() const { return t_; } const Cur &cur() const { return c_; } };
int main() { Lexer l("let x = 10 yes"); while (l.peek().b) { printf("%c %.*s\n", l.peek().k, l.peek().n, l.peek().b); l.next(); } l.reset(); printf("%c %d %s %d\n", l.peek().k, l.peek().n, l.cur().b, l.cur().n); }
