template <class T> int g(T) { return 0; }
template <class T> int g(T, ...) { return 1; }
int main() { return g(1); }
