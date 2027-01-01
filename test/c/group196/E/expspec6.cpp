extern "C" int printf(const char *, ...);
template <class T> int f(T) { return 1; }
template <class T> int g() { return 2; }
template <> int f<int>(int);
template <> int f(long);
template <> int g<int>();
template <class T> struct V { int a() { return 5; } };
template <> struct V<int> { int a(); static int s; };
template <class T> int va = 3;

int main() { V<int> v; V<char> w; printf("%d %d %d %d %d %d %d %d %d\n", f(1), f(2L), f('a'), g<int>(), g<long>(), v.a(), w.a(), V<int>::s, va<char>); }
