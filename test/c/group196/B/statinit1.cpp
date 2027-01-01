/* a static data member of a constant has it before any code runs (1.6.196) */
extern "C" int printf(const char *, ...);
template <class T> struct A { static inline int in = 5; static inline int inf = 5.5; static int o; static int of; static const int k = 2.5; static T d; static inline double db = 3; static inline unsigned char uc = 3.5f * 2; };
template <class T> int A<T>::o = 6;
template <class T> int A<T>::of = 6.5;
template <class T> T A<T>::d = 7;
struct S { static inline int in = 5; static inline int inf = 5.5; static int o; static int of; static const int k = 2.5; static double d; static inline float ff = 5; };
int S::o = 6; int S::of = 6.5; double S::d = 7;
static_assert(S::k == 2 && A<int>::k == 2, "k");
int gi = 5.5; double gd = 3;
__attribute__((constructor(101))) void early() { printf("%d %d %d %d %d %d %d %d %d\n", A<int>::in, A<int>::inf, A<int>::o, A<int>::of, A<int>::k, A<int>::d, S::in, S::inf, (int)A<int>::uc); }
int main() { int arr[A<int>::k]; switch (gi - 3) { case A<int>::k: printf("case\n"); } return A<int>::in + A<int>::inf + A<int>::o + A<int>::of + A<int>::k + A<int>::d + A<double>::d + A<int>::db + A<int>::uc + S::in + S::inf + S::o + S::of + S::k + S::d + S::ff + gi + gd + sizeof(arr); }
