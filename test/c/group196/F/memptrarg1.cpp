// a member's address as a template's argument, in an instance walked again (1.6.214)
extern "C" int printf(const char *, ...);
struct A { int v, w; int f(int k) { return v + k; } int g(int) const { return w; } }; struct L { L *n; };
template <class T, int T::*P> struct Get { static int of(const T &t) { return t.*P; } template <class F> static void each(T &t, F f) { f(t.*P); } };
template <class T, int (T::*M)(int)> struct Call { static int of(T *t, int k) { return (t->*M)(k); } template <class F> static int with(T &t, F f) { return f((t.*M)(1)); } };
template <class T, int (T::*M)(int) const> int cg(const T &t) { return (t.*M)(0); }
int main() { A a{3, 40}; int s = 0; Get<A, &A::w>::each(a, [&](int &x) { x++; s += x; }); Get<A, &A::v>::each(a, [&](int &x) { x *= 2; s += x; }); printf("%d %d %d\n", s, Get<A, &A::v>::of(a), Get<A, &A::w>::of(a)); printf("%d %d %d\n", Call<A, &A::f>::of(&a, 5), Call<A, &A::f>::with(a, [](int k) { return k * 10; }), cg<A, &A::g>(a)); }
