// the last element of a vector or a stack, and a map's under a constant key, each hold their own borrow; a bound function's call stores nothing
#include <cstdio>
#include <functional>
#include <map>
#include <stack>
#include <vector>
static int rd(int *a, int *b) { return *a + *b; }
static auto bind1(int *a) { return std::bind(rd, a, std::placeholders::_1); }
static int vec() { int a = 1; std::vector<int *> v; v.push_back(&a); { int b = 2; v.push_back(&b); std::printf("%d\n", *v.back()); v.pop_back(); } return *v[0] + (int)v.size(); }
static int stk() { int a = 1; std::stack<int *> s; s.push(&a); { int b = 2; s.push(&b); std::printf("%d\n", *s.top()); s.pop(); } return *s.top(); }
static int mp() { int a = 1; std::map<int, int *> m; m[1] = &a; { int b = 2; m[2] = &b; std::printf("%d\n", *m[2]); m.erase(2); } return *m[1] + (int)m.size(); }
static int bnd() { int a = 1; auto f = bind1(&a); int s = 0; { int x = 2; s = f(&x); } s += [&] { int y = 3; return f(&y); }(); return s; }
static int lp() { std::vector<const char *> v; int n = 0; for (int i = 0; i < 3; i++) { char b[4] = "ab"; b[0] = (char)('a' + i); v.push_back(b); n += v[v.size() - 1][0]; } return n + (int)v.size(); }
int main() { std::printf("%d\n", vec()); std::printf("%d\n", stk()); std::printf("%d\n", mp()); std::printf("%d\n", bnd()); std::printf("%d\n", lp()); return 0; }
