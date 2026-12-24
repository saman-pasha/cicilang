extern "C" int printf(const char *, ...);
int v = 3, w = 4;
namespace n { int v = 1, w = 2; int seen = 0;
 struct B { int v = 30; }; struct S : B { int w; S(int x); S(int v, char); ~S(); int s() const; }; S::S(int x) : w(v + x) { v += 1; } S::S(int v, char) : w(v) { { int w = 50; seen += w; } w += n::v; } S::~S() { seen += v + w; } int S::s() const { return v * 100 + w; }
 struct O { struct I { int w; I(int x); ~I(); }; }; O::I::I(int x) : w(x) { w += 1; } O::I::~I() { seen += w; }
 struct C { C(int v); int k; }; C::C(int v) : k(v) { int w = k; { int v = 9; w += v; } k = w + v; } }
int main() { { n::S a(5), b(6, 'c'); printf("%d %d %d\n", a.s(), b.s(), n::seen); } { n::O::I i(4); n::seen = i.w * 1000; } printf("%d %d\n", n::seen, n::C(7).k); }
