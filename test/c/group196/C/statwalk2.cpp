// ... in C++, through the reference of a range-based for (1.6.214)

#include <cstdio>
#include <cstdlib>
#include <cstring>
typedef enum { TK_NUM, TK_ID, TK_OP, TK_END } TokKind;
typedef struct Token { TokKind kind; union { double num; char id[16]; char op; } u; } Token;
typedef struct { const char *src; size_t pos; Token cur; } Lexer;
typedef double (*BinFn)(double, double);
typedef struct { char op; int prec; BinFn fn; } OpDef;
typedef enum Flags { F_NONE = 0, F_TRACE = 1 << 0, F_STRICT = 1 << 1, F_ALL = F_TRACE | F_STRICT } Flags;
static double add(double a, double b) { return a + b; } static double sub(double a, double b) { return a - b; } static double mul(double a, double b) { return a * b; } static double dv(double a, double b) { return a / b; }
static const OpDef ops[] = {{'+', 1, add}, {'-', 1, sub}, {'*', 2, mul}, {'/', 2, dv}};
static const OpDef *find_op(char c) { for (const auto &o : ops) if (o.op == c) return &o; return nullptr; }
static void next(Lexer *lx) {
  while (lx->src[lx->pos] == ' ') lx->pos++;
  char c = lx->src[lx->pos];
  if (!c) { lx->cur = Token{TK_END, {}}; return; }
  if (c >= '0' && c <= '9') { char *end; lx->cur.kind = TK_NUM; lx->cur.u.num = strtod(lx->src + lx->pos, &end); lx->pos = end - lx->src; return; }
  if (c >= 'a' && c <= 'z') { int n = 0; lx->cur.kind = TK_ID; while (lx->src[lx->pos] >= 'a' && lx->src[lx->pos] <= 'z' && n < 15) lx->cur.u.id[n++] = lx->src[lx->pos++]; lx->cur.u.id[n] = 0; return; }
  lx->cur.kind = TK_OP; lx->cur.u.op = c; lx->pos++;
}
typedef struct { const char *name; double val; } Var;
static Var vars[] = {{"x", 3}, {"pi", 3.25}};
static double expr(Lexer *lx, int prec);
static double atom(Lexer *lx) {
  Token t = lx->cur; next(lx);
  switch (t.kind) {
    case TK_NUM: return t.u.num;
    case TK_ID: for (size_t i = 0; i < sizeof vars / sizeof *vars; i++) if (!strcmp(vars[i].name, t.u.id)) return vars[i].val; return 0;
    case TK_OP: if (t.u.op == '(') { double v = expr(lx, 1); next(lx); return v; } if (t.u.op == '-') return -atom(lx); return 0;
    default: return 0;
  }
}
static double expr(Lexer *lx, int prec) {
  double l = atom(lx);
  while (lx->cur.kind == TK_OP) { const OpDef *o = find_op(lx->cur.u.op); if (!o || o->prec < prec) break; next(lx); double r = expr(lx, o->prec + 1); l = o->fn(l, r); }
  return l;
}
template <typename T, size_t N> static size_t count(const T (&)[N]) { return N; }
static double eval(const char *s) { Lexer lx = {s, 0, {TK_END, {0}}}; next(&lx); return expr(&lx, 1); }
int main() {
  const char *tests[] = {"1 + 2 * 3", "(1 + 2) * 3", "x * x - 1", "-pi * 2", "10 / 4 - 1 - 1"};
  for (size_t i = 0; i < count(tests); ++i) printf("%s = %g\n", tests[i], eval(tests[i]));
  Flags f = static_cast<Flags>(F_TRACE | F_STRICT); printf("%d %d %zu\n", f == F_ALL, (f & F_STRICT) != 0, sizeof(Token));
  Token toks[2]; memset(toks, 0, sizeof toks); toks[1].kind = TK_ID; strcpy(toks[1].u.id, "abc"); Token cp = toks[1]; printf("%d %s\n", cp.kind, cp.u.id);
}
