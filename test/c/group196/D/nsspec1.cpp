// a specialization by its namespace's name, beside a template of the name at file scope
extern "C" int printf(const char *, ...);
template <class T> struct A { static const int n = 5; int m() { return 0; } }; template <class T> int f(T) { return 0; } template <class T> int v = 0;
namespace n { template <class T> struct A { static const int n = sizeof(T); int m() { return 1; } }; template <class T> int f(T) { return 1; } template <class T> int v = 1; namespace k { template <class T> struct B { int b = 1; }; } }
template <> struct n::A<char> { static const int n = 99; int m() { return 2; } };
template <class T> struct n::A<T *> { static const int n = 98; int m() { return 3; } };
template <> int n::f<int>(int) { return 2; }
template <> int n::f(char) { return 3; }
template <> int n::v<int> = 2;
template <> int n::A<long>::m() { return 4; }
int main() { printf("%d %d %d\n", n::A<char>::n, n::A<int *>::n, n::A<int>::n); printf("%d %d %d\n", n::A<char>().m(), n::A<long>().m(), n::A<int>().m()); printf("%d %d %d\n", n::f(1), n::f('a'), n::f(1L)); printf("%d %d\n", n::v<int>, n::v<char>);
  printf("%d %d %d %d %d\n", A<char>::n, A<int *>::n, A<long>().m(), f(1), v<int>); return 0; }
