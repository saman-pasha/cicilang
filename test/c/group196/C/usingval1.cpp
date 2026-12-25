extern "C" int printf(const char *, ...);
namespace a { int f(int x) { return x; } int g() { return 1; } } namespace b { int f(double) { return 7; } int f(const char *) { return 8; } struct S { }; int g(S) { return 2; } }
using a::f; using b::f; int f(char, char) { return 9; } int call(int (*h)(const char *)) { return h(""); } int call2(int (*h)(char, char)) { return h('a', 'b'); }
int main() { int (*p)(double) = f; int (*q)(int) = f; int (*r)(const char *) = &f; auto s = static_cast<int (*)(char, char)>(f); printf("%d %d %d %d %d %d\n", p(1.0), q(3), r("x"), s('a', 'b'), call(f), call2(f)); using a::g; using b::g; int (*t)(b::S) = g; int (*u)() = g; int (*v[])(int) = { f }; u = g; printf("%d %d %d\n", t({}), u(), v[0](4)); }
