template <class T> int f(T a) { int x; x = nullptr; return x; }
int main() { return f<int>(1) + f(2L); }
