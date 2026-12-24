extern "C" int printf(const char *, ...);
template <class T> struct N { static int id() { return 1; } int m() { return 2; } static int n; };
template <class T> int N<T>::n = 3;
template <> int N<int>::id();
template <> int N<int>::m();
template <> int N<int>::n;
int main() { N<int> a; N<long> b; printf("%d %d %d %d %d %d\n", N<int>::id(), a.m(), N<int>::n, N<long>::id(), b.m(), N<long>::n); }
