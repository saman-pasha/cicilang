template <class T> int f(T) { return 1; } template <class T> int f(T &&) { return 2; } int main() { return f(1); }
