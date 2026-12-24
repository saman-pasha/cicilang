extern "C" int printf(const char *, ...);
#define EI(c) __attribute__((enable_if(c, "no")))
namespace n { template <class T> int u(T *p, int k) EI(k > 2) EI(p == nullptr) { return 1; } template <class T> int u(T *p, int k) EI(k > 2) { return 2; } template <class T> int u(T *p, int k) { return 3; } }
template <class T, int N> int arr(T (&a)[N], int i) EI(i < 0 || i >= N) = delete;
template <class T, int N> int arr(T (&a)[N], int i) { return a[i]; }
template <class T> T mx(T a, T b) EI(__builtin_constant_p(a) && __builtin_constant_p(b)) { return a > b ? a : b; }
template <class T> T mx(T a, T b) { return -1; }
struct S { template <class T> int m(T x) EI(x > 1) { return 8; } };
int main() { int a[3] = {4, 5, 6}; int z = 2; printf("%d %d %d\n", n::u((int *)nullptr, 3), n::u(a, 3), n::u(a, 1)); printf("%d %d\n", arr(a, 1), arr(a, z)); printf("%d %d\n", mx(3, 4), mx(3, z)); S s; printf("%d\n", s.m(3)); }
