// friends declared only in their class, found through an argument's class (1.6.152; [basic.lookup.argdep]/2, /4): a
// reference's, a pointer's and a functional cast's class, before the friend's declaration at namespace scope, and a call
// of no class's argument after it
extern "C" int printf(const char *, ...);
struct H { int v; H(int x) : v(x) {} friend int peek(const H &); friend int poke(H *p) { return p->v + 1; } };
int use(const H &r, H *p) { return peek(r) + poke(p) + peek(H(2)); }
int peek(const H &h) { return h.v; }
int main() {
  H h(3);
  printf("%d %d\n", use(h, &h), peek(5));
  return 0;
}
