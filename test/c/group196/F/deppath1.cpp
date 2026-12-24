struct S { [[deprecated]] static int s; int b; [[deprecated("x")]] static int f(); };
namespace m { struct S { static int s; }; int g(int s) { return S::s + s; } }
int h(S *s) { return s->b + S::s + S::f(); }
int k(int s, int f) { return m::S::s + s + S::s + f; }
int l(int b) { int s = 2; return S::s + s + ::S::s; }
template <class T> int t(T s) { return S::s + (int)s; }
int main() { return t(1); }
