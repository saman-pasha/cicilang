extern "C" int printf(const char *, ...);
enum class Op : unsigned char { a, b, c }; struct Ins { Op op; int arg = 0; };
constexpr const char *names[] = {"x", "y", "z"}; constexpr const char *name(Op o) { return names[static_cast<int>(o)]; }
int num(Op o, int k) { return static_cast<int>(o) + k; } struct S { Op o; explicit S(Op x) : o(x) {} int m(Op y) const { return y == o; } };
template <class T> int t(Op o, T v) { return static_cast<int>(o) * v; }
int main() { const Op p = Op::b; const Ins prog[] = {{Op::a, 5}, {Op::c}}; const Op q[] = {Op::b, Op::c}; volatile Op w = Op::c; const S s(p); const Ins &r = prog[1];
  printf("%s %s %d %d %d %d %d %d\n", name(prog[1].op), name(p), num(q[1], 1), s.m(p), t(p, 5), num(r.op, 0), num(w, 0), S(q[0]).m(Op::b)); }
