extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("~%d ", v); } int g() const { return v; } };
struct D : S { int w = 8; using S::S; }; D md(int x) { return D(x); }
void line(const char *w) { printf("%s\n", w); }
void rr(S &&s) { printf("r%d ", s.v); } void cr(const S &s) { printf("r%d ", s.v); }
int main() {
  bool t = true; S q(9);
  { S a = static_cast<S &&>(md(3)); line("1"); } line("");
  { S a((S &&)md(3)); line("2"); } line("");
  { rr(static_cast<S &&>(md(3))); line("3"); } line("");
  { cr(static_cast<const S &>(md(3))); line("4"); } line("");
  { int k = static_cast<S &&>(md(3)).v; printf("%d ", k); line("5"); } line("");
  { S a = t ? static_cast<S &&>(md(3)) : static_cast<S &&>(q); line("6"); } line("");
  { S &&a = static_cast<S &&>(md(3)); line("7"); } line("");
  { const S &a = static_cast<const S &>(md(3)); printf("%d ", a.v); line("8"); } line("");
  { S a = md(3); line("9"); } line("");
  { S a = t ? S(md(3)) : q; line("A"); } line("");
  { int k = static_cast<const S &>(D(4)).g(); printf("%d ", k); line("B"); } line("");
}
