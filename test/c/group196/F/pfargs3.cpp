// value arguments in __PRETTY_FUNCTION__: objects, functions, members, enumerators (1.6.214)
extern "C" int puts(const char *);
#define P puts(__PRETTY_FUNCTION__)
namespace a { struct X {}; X ax; void f() {} int arr[3]; enum class S { s1 }; } a::X gx; void g(int) {} struct St { static int s; int m; void h(); }; int St::s;
template <a::X &r> void gr() { P; } template <a::X *r> void gp() { P; } template <void (*f)()> void gf() { P; } template <void (*f)(int)> void gg() { P; } template <int *p> void ga() { P; } template <int St::*m> void gm() { P; } template <auto v> void gv() { P; } template <a::S... s> void gs() { P; }
template <void (&f)()> void gfr() { P; } template <class T, T t> struct W { void m() { P; } }; template <template <class> class T> void gt() { P; } namespace a { template <class T> struct V {}; }
int main() { gr<gx>(); gr<a::ax>(); gp<&gx>(); gp<&a::ax>(); gf<a::f>(); gf<&a::f>(); gg<g>(); gm<&St::m>(); ga<&St::s>(); gv<&gx>(); gv<a::S::s1>(); gv<3>(); gs<a::S::s1>(); gfr<a::f>(); W<a::X *, &gx>().m(); W<a::S, a::S::s1>().m(); gt<a::V>(); ga<nullptr>(); ga<a::arr>(); }
