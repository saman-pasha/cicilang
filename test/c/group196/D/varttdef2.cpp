// ... in a parameter's type and default argument, a nested class, a static member
extern "C" int printf(const char *, ...);
template <class T> constexpr int sz = sizeof(T);
template <class A> struct Traits { using type = A; };
template <class T, int N> struct Ar { T v[N]; };
struct Pl { using pointer = Traits<short>::type; int m[sz<pointer>]; int f(Ar<pointer, sz<pointer>> a, int k = sz<pointer>) { return sizeof a + k; } int g() { return f({}); } };
template <class T> struct Q { using pointer = typename Traits<T>::type; int f(Ar<pointer, sz<pointer>> a, int k = sz<pointer>) { return sizeof a + k; } int g() { return f({}); }
  struct In { int m[sz<pointer>]; int h(int z = sz<pointer> * 3) { return z; } }; In i; static int s(int q = sz<pointer>); };
template <class T> int Q<T>::s(int q) { return q + 1; }
int main() { Pl p; Q<int> q; Q<char> r; printf("%d %d %d %d\n", (int) sizeof p, p.g(), q.g(), r.g()); printf("%d %d %d %d %d %d\n", q.i.h(), r.i.h(), (int) sizeof q.i, (int) sizeof r.i, q.s(), r.s()); return 0; }
