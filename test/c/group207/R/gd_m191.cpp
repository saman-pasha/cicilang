template <class T> int g(T, int *) { return 1; } template <class T> int g(T, long) { return 2; } int main() { return g(1, {3}) - 2; }
