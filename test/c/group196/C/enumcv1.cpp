extern "C" int printf(const char *, ...);
namespace a { inline namespace v2 { enum class St { x, y }; const char *name(St s) { return s == St::y ? "y" : "x"; } } enum struct Ot : char { p, q }; int pick(St) { return 1; } int pick(Ot) { return 2; } template <class T> int tag(T t, St s) { return (int)s + (int)t; } }
namespace b { using a::St; using Al = a::Ot; struct J { St s = St::y; Al o = Al::q; const char *n() const { return a::name(s); } int k() const volatile { return a::pick(o); } }; const char *g(const J &j) { return a::name(j.s); } int h(const J *j) { return a::pick(j->o) * 10 + a::pick(j->s); } int t(const St &s) { return a::tag(a::Ot::q, s); } }
void take(const a::St &); int ov(const a::St &) { return 1; } int ov(int) { return 2; }
int main() { const b::J j; const auto s = a::St::x; printf("%s %s %s %d %d %d %d\n", b::g(j), j.n(), a::name(s), j.k(), b::h(&j), b::t(j.s), ov(j.s)); }
