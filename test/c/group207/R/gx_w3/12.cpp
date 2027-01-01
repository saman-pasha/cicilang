struct N { int type; };
template <class T> typename T::type f(T a) { return 10; }
template <class T> auto g(T a) -> decltype(a.foo()) { return 10; }
template <class T, class U = typename T::x> int h(T a) { return 10; }
template <class T> decltype(T() + 1) k(T a) { return 10; }
int main() { f(N()); g(N()); g(1); h(1); h(N()); k(N()); }
