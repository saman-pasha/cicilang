// 1.6.214: a template's operator over its own parameters is asked no class parameter
template <class T> struct V { T t; }; template <class T> int operator+(T *a, int b) { return 0; }
template <class T> V<T> operator%(V<T> a, V<T> b) { return a; }
template <class T> int operator!(int) { return 1; }
int operator-(int a, int b) { return 0; }
template <class T> void f(int a = 1, T b) {}
int main() { return 0; }
