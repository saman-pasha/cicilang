enum [[deprecated]] E { a = 1, b = 4 };
typedef int T [[deprecated]];
template <class X> int pick(X) { return 1; }
template <> int pick(E) { return 2; }
template <> int pick(T x) { T y = x; return y + a; }
template <class X> struct W { X x; };
template <> struct W<E> { E e; int f(T t) { return t; } };
template <> struct W<char> { E e; int f(T t) { return t; } };
template <class X> int two(X, E);
template <class X> int two(X, E e) { return e; }
int main() { return 0; }
