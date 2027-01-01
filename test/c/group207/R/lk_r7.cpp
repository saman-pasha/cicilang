// a call's name in a template's signature is mangled as it is written, asked by clang++'s symbols
extern "C" int printf(const char *, ...);
namespace a { struct S {}; int f(S) { return 3; } int g(S, int) { return 5; } } namespace b { int f(int) { return 4; } int g(int, int) { return 6; } template <class Q> auto tr(const Q &x, int) -> decltype(f(x)) { return f(x) * 10; } template <class Q> auto tg(const Q &x) -> decltype(g(x, 1)) { return g(x, 1) * 10; } }
int s1(const a::S &, int) asm("_ZN1b2trIN1a1SEEEDTcl1ffp_EERKT_i"); int s2(const int &, int) asm("_ZN1b2trIiEEDTcl1ffp_EERKT_i"); int s3(const a::S &) asm("_ZN1b2tgIN1a1SEEEDTcl1gfp_Li1EEERKT_"); int s4(const int &) asm("_ZN1b2tgIiEEDTcl1gfp_Li1EEERKT_");
int main() { int r = b::tr(a::S(), 0) + b::tr(1, 0) + b::tg(a::S()) + b::tg(1); printf("%d %d %d %d %d\n", r, s1(a::S(), 0), s2(1, 0), s3(a::S()), s4(1)); return 0; }
