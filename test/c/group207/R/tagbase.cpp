// a class template's instance given for another instance that it derives from, and a parameter of one template at two depths (1.6.218)
extern "C" int printf(const char *, ...);
template <class T, int N> struct B {}; template <class T> struct D : B<T, 1> {}; struct F : D<int> {};
template <class T> struct chain : chain<T *> {}; template <class T> struct chain<T **> { };
template <class T> int f(B<T, 1>) { return sizeof(T); }
template <class T> int g(chain<T **>) { return sizeof(T); }
template <int N> struct tag : tag<N - 1> {}; template <> struct tag<0> {};
template <class T> int h(T, tag<1>) { return 1; } template <class T> int h(T, tag<0>) { return 0; } template <class T> int h(T, tag<7>) { return 7; }
template <class T> int k(T, const tag<0> &) { return 0; } template <class T> int k(T, const tag<2> &) { return 2; }
int main() { printf("%d %d %d %d %d %d\n", f(F()), 1, h(1, tag<3>()), h(1, tag<0>()), h(1, tag<9>()), k(1, tag<5>())); }
