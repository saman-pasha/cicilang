// A PRIVATE COPY OF AN ARGUMENT has the note of the constructor's declaration alone, a deleted one's the note of the parameter.
class K { K(const K &); public: K(); };
class X { X(X &&); public: X(); X(const X &); };
class Z { Z(const Z &) = default; public: Z(); };
struct D { D(); D(const D &) = delete; };
void f(K k); void g(X x, int); void h(int, Z); void d(D q); struct S { void m(K k); static void s(K); S(K); }; void v(int, ...);
X mx(); template <class T> void t(T a);
int main() { K k; X x; Z z; D q; S *s = nullptr; f(k); g(static_cast<X &&>(x), 1); h(1, z); d(q); s->m(k); S::s(k); S y(k); t(k); }
