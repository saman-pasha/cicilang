// what nothing of the unit names is not in the program: each names a function or an object that no unit defines
extern "C" int printf(const char *, ...);
int nowhere(); extern int nobody;
struct K { virtual int f() { return nowhere(); } virtual ~K() {} }; struct Q : K { int f() override { return nowhere(); } };
struct M { int m() { return nowhere(); } static int s() { return nobody; } }; template <class T> struct G { T t; int g() { return nowhere(); } }; using GI = G<int>;
namespace { int h() { return nowhere(); } struct A { virtual int v() { return h(); } }; int *np = &nobody; }
static int s1() { return nowhere(); } static int s2() { return s1(); } static int (*tab[2])() = {s1, s2};
inline int in() { return nowhere(); } typedef decltype(in()) IT;
static int live = 7; static int lf() { return live; } static int (*lt[1])() = {lf};
struct L { virtual int f() { return lf() + 1; } }; __attribute__((used)) static int kept() { return 3; }
int main() { L l; L *p = &l; IT x = 2; printf("%d %d %d\n", p->f(), lt[0](), x); }
