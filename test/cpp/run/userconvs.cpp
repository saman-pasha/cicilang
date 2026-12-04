// A user-defined conversion ranks below every standard one ([over.ics.rank]/2.2), and a return is a copy-initialization that
// takes the value's conversion function where no constructor takes its class as it is ([over.match.copy]/1.2) (1.6.114)
#include <cstdio>
struct Base { int b; };
struct Der : Base { operator int() const { return 7; } };
struct Plain { int x; Plain(int a) : x(a) {} Plain(const Base &bb) : x(bb.b + 50) {} };
struct Both { int v; operator int() const { return v; } operator Plain() const { return Plain(v + 100); } };
static void f(const Base &bb) { std::printf("base %d\n", bb.b); }
static void f(int i) { std::printf("int %d\n", i); }
static Plain fromder() { Der d; d.b = 3; return d; }
static Plain fromboth() { return Both{3}; }
int main() {
  Der d; d.b = 1;
  f(d);
  Plain p(d), q{d}, r = d;
  std::printf("%d %d %d %d\n", p.x, q.x, r.x, fromder().x);
  Plain u = Both{1}; Both b{2}; Plain w = b;
  std::printf("%d %d %d\n", u.x, w.x, fromboth().x);
  return 0;
}
