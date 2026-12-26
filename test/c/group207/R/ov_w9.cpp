int f(...) { return 1; } template <class T> int f(T) { return 2; } template <class T> int f(T &&) { return 4; }
int main() { return f("xy"); }
