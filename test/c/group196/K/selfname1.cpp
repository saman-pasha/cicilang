// an object named in its own initializer (1.6.214; [basic.scope.pdecl]/1)
extern "C" int printf(const char *, ...);
struct N { N *n; int k; };
N g = { &g, sizeof g };
int ga[] = { (int)sizeof g, sizeof(ga[0]) };
int h() { static int c = sizeof c; return c; }
int h2() { N b = { &b, sizeof b }; return b.k; }
int h3() { int b{sizeof b}; int c[2] = { sizeof c }; return b + c[0]; }
int main() { printf("%d %d %d %d %d\n", g.k, h(), h2(), h3(), ga[1]); }
inline int h9() { static N a = { &a, sizeof a }; static int c = sizeof c; return a.n == &a ? a.k + c++ : 0; }
int r9 = h9() + h9(); int x9 = printf("%d\n", r9);
