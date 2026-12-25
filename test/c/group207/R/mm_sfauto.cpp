template <class T> auto g(T) -> typename T::type { return 0; } template <class T> int g(T, ...) { return 1; }
struct X { typedef int type; };
int main() { return g(X()); }
