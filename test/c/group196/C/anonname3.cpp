extern "C" int printf(const char *, ...);
struct anon { int v; anon(int v) : v(v) {} int get() const { return v; } static int s; }; int anon::s = 2; namespace n { struct Q { int anon; }; int anon(int a, ::anon b) { return a + b.v; } } template<class anon> anon idt(anon a) { return a; } class K { int anon = 6; public: int g() { return anon; } auto l() { return [anon = 1, this] { return anon + this->anon; }; } };
template <class anon> const char *pn() { return __PRETTY_FUNCTION__; }
int main() { anon a(3); struct { int x, y; } anon = { 4, 5 }; auto [p, q] = anon; n::Q w{ 7 }; printf("%d %d %d %d %d %d %d %d\n", a.get(), p + q, n::anon(1, a), w.anon, ::anon::s, idt(9), K().g(), K().l()()); printf("%s %s\n", __func__, pn<int>()); return 0; }
