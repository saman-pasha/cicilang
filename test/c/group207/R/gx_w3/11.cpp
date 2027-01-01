struct N { };
template <class T> typename T::type f(T a) { return 10; }
int main() { return f(N()); }
