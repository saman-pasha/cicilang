enum E { E0, E1 };
template <class T> typename T::type f(T) { return 1; }
int main() { return f(E1); }
