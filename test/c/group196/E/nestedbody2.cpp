extern "C" int printf(const char *, ...);
int g = 1; int h(int a) { return a; }
struct S { static int g; static int h(int a) { return a * 10; } int m = 5; struct Mid { struct Deep { int d = 2; int k() { return g + d; } auto au() { return h(d); } } deep; int k() { return g + deep.k(); } S *up = nullptr; int um(S *s) { return s->m + s->me(); } } mid; int me() { return mid.k(); } };
int S::g = 100; template <class T> struct Tt { static T g; struct In { T k() { return g; } virtual ~In() {} In() { c = (int)g; } int c; } in; int all() { return (int)in.k() + in.c; } }; template <class T> T Tt<T>::g = 40;
struct R { struct It { int i; bool operator!=(const It &o) const { return i != o.i; } It &operator++() { ++i; return *this; } int operator*() const { return i * scale; } }; static const int scale = 3; It b{0}, e{3}; It begin() const { return b; } It end() const { return e; } }; const int scale = 1000;
int main() { S s; printf("%d %d %d %d\n", s.me(), s.mid.um(&s), s.mid.deep.au(), Tt<int>().all()); for (int x : R()) printf("%d ", x); printf("\n"); }
