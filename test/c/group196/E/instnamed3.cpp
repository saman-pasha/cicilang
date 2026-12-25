template <class T> struct A { static_assert(sizeof(T) == 4, "four"); T t; };
template <class T> struct K { int n; T q; };
template <class T> struct K2 { int n; T q; };
K2<K<A<long long>>> k3;
int main() { return 0; }
