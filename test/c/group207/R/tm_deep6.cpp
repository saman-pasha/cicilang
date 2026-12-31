template <class T> auto g(T t) { return g(&t); }
int main() { g(1); }
