extern "C" int printf(const char *, ...);
template <class D> struct Eq { friend int twice(const D &d) { return 2 * val(d); } static int size() { return sizeof(D); } };
struct Holder { struct In : Eq<In> { int k = 3; friend int val(const In &i) { return i.k; } }; struct Two : In, Eq<Two> { int z; friend int val(const Two &t) { return t.z; } } two; static int g; struct Q { int f() { return g; } }; };
int Holder::g = 8;
template <class T> struct Tm { struct In : Eq<In> { T k; friend int val(const In &i) { return (int)i.k; } }; In in; };
namespace n { struct H { class In : public Eq<In> { int k = 5; friend int val(const In &i) { return i.k; } }; }; }
int main() { Holder h; h.two.z = 9; Holder::In i; Tm<char> t{}; t.in.k = 4; n::H::In j; printf("%d %d %d %d %d %d\n", twice(i), twice(h.two), twice(t.in), twice(j), Holder::In::size(), Holder::Q().f()); }
