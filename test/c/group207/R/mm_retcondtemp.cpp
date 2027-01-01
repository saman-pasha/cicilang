extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("~%d ", v); } int g() const { return v; } S *me() { return this; } explicit operator bool() const { return v > 1; } };
S mk(int x) { return S(x); } void line(const char *w) { printf("%s\n", w); }
S r1(S &q) { return mk(6).v > 0 ? q : mk(1); } S r2(S &q) { return mk(6) ? q : mk(1); } S r3(bool c, S &q) { return c ? mk(6).v > 0 ? q : mk(1) : q; } S r4(S &q) { return mk(6).v > 0 ? mk(6).v > 9 ? mk(2) : q : q; }
S r5() { S a(1), b(2); return mk(6) ? a : b; } S r6(S &q) { return (mk(3), mk(6) ? q : mk(1)); } S r7(S &q) { return S(4) && mk(6) ? q : S(2); } int r8(S &q) { return mk(6) ? q.g() : mk(1).g(); }
const S &r9(S &q) { return mk(6) ? q : *q.me(); }
int main() { S q(9); { S a = r1(q); line("1"); } { S a = r2(q); line("2"); } { S a = r3(true, q); S b = r3(false, q); line("3"); } { S a = r4(q); line("4"); } { S a = r5(); line("5"); } { S a = r6(q); line("6"); } { S a = r7(q); line("7"); }
  printf("%d %d", r8(q), r9(q).v); line("8"); { S a = mk(6) ? q : mk(1); line("9"); } { S a(mk(6) ? mk(5).v > 0 ? q : mk(3) : mk(1)); line("A"); } }
