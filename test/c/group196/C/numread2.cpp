extern "C" int printf(const char *, ...);
struct Err { int pos; const char *what; }; struct Tok { int k; int at; }; struct P { Tok t; int run() { if (t.k != 1) throw Err{ t.at, "expected )" }; return 0; } int r2() { throw Err{ t.at + 1, "b" }; } };
int main() { extern int more(); more(); try { P p{ { 0, 4 } }; p.run(); } catch (const Err &e) { printf("%d %s\n", e.pos, e.what); } }
struct Q { int a[3]; Tok t; const char *n; }; void h(Q &q, int i) { throw Err{ q.a[i] + q.t.k, "lit" }; } int more() { Q q = { { 1, 2, 3 }, { 7, 8 }, "nm" }; try { h(q, 2); } catch (Err &e) { printf("%d %s\n", e.pos, e.what); } return 0; }
