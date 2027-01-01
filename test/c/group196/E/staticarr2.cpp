extern "C" int printf(const char *, ...);
struct S { int a; constexpr S(int x) : a(x * 2) {} }; struct D { int a; D(int x) : a(x + 1) { printf("+%d ", a); } D(const D &o) : a(o.a) { printf("c%d ", a); } ~D() { printf("~%d ", a); } }; int two() { return 2; }
struct I { static inline S w[2] = {3, 4}; static inline D d[2] = {two(), D(5)}; static constexpr S c[2] = {1, 2}; static int k; }; int I::k = 4;
template <class T> struct Q { static T arr[2]; static const int n = 3; static T by[2]; static inline T in[2] = {n, 1}; static int s() { return arr[0].a + by[1].a + in[0].a; } };
template <class T> T Q<T>::arr[2] = {7, 8}; template <class T> T Q<T>::by[2] = {n, two()};
struct P { int x, y; }; template <class T> struct R { static P ps[2]; static D none[2][2]; }; template <class T> P R<T>::ps[2] = {{1, 2}, {3, two()}}; template <class T> D R<T>::none[2][2] = {{1, 2}, {3, 4}};
int main() { printf("|\n"); printf("%d %d %d %d\n", I::w[1].a, I::d[1].a, I::c[1].a, I::k); printf("%d\n", Q<S>::s()); printf("%d\n", R<int>::ps[1].y + R<int>::none[1][0].a); static_assert(I::c[1].a == 4, ""); }
