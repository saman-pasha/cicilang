extern "C" int printf(const char *, ...);
template <class T, class U = int> struct A { static const int n = 5; };
namespace n { template <class T = int> struct A { static const int n = sizeof(T); }; }
template <> struct n::A<char> { static const int n = 99; };
int main() { printf("%d %d %d\n", n::A<char>::n, n::A<>::n, A<char>::n); return 0; }
