extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("~%d ", v); } };
struct P { S a; int k; }; P mk(int x) { return P{S(x), 1}; }
struct D : S { using S::S; }; D md(int x) { return D(x); }
void line(const char *w) { printf("%s\n", w); }
template <class T> void both(bool b, T t) { T q(2); T a = b ? mk(3).a : q; T c{(b ? q : mk(4).a)}; line("t"); }
int main() {
  bool t = true, f = false; S q(9);
  { S a{(t ? mk(1).a : q)}; line("1"); } line("");
  { S a = t ? mk(1).a : q; line("2"); } line("");
  { S a(f ? q : mk(2).a); line("3"); } line("");
  { S a = t ? mk(1).a : mk(2).a; line("4"); } line("");
  { S a = t ? (S &&)q : q; line("5"); } line(""); q.v = 9;
  { S a = f ? q : static_cast<S &&>(q); line("6"); } line(""); q.v = 9;
  { S a = t ? mk(1).a : S(7); line("7"); } line("");
  { S a = f ? S(7) : (mk(1).a); line("8"); } line("");
  { const S c(5); S a = t ? c : mk(1).a; line("9"); } line("");
  { S a = t ? (printf("k "), mk(1).a) : q; line("A"); } line("");
  { int r = (t ? mk(1).a : q).v; printf("%d ", r); line("B"); } line("");
  { const S &a = t ? mk(1).a : q; printf("%d ", a.v); line("C"); } line("");
  { P p{S(4), 2}; S a = t ? static_cast<P &&>(p).a : q; line("D"); } line("");
  { S a = t ? static_cast<S &&>(md(3)) : q; line("E"); } line("");
  both(true, S(1)); both(false, S(1)); line("");
  { P p[2] = {{S(1), 1}, {S(2), 2}}; S a = t ? static_cast<P &&>(p[1]).a : q; line("F"); } line("");
}
