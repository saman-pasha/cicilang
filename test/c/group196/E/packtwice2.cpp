struct A {}; struct B {}; template <class T> void f(T, T) {}
template <class... As> struct L {}; template <class... As> int g(L<As...>, As...) { return 1; }
int main() { f(A(), B()); g(L<A>(), B()); g(L<int, char>(), 1); return g(L<int, char>(), 1, 'c'); }
