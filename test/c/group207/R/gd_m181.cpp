template <class T> int f(T) { return 1; } template <class T> int f(T &&) { return 2; } int main() { int i = 0; return f(i); }
