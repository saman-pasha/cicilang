extern "C" int printf(const char *, ...);
struct Out { template <class T> struct In { int n; In(); ~In(); int g(); static int c; int h() { return n + 1; } }; };
template <class T> Out::In<T>::In() : n(6) {}
template <class T> Out::In<T>::~In() { printf("~In "); }
template <class T> int Out::In<T>::g() { return n; }
template <class T> int Out::In<T>::c = 12;
int main() { Out::In<int> a; printf("%d %d %d %d\n", a.n, a.g(), a.h(), Out::In<int>::c); }
