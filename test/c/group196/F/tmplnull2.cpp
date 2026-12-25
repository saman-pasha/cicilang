template <class T> int f(T a) { int x = "a"; return x; }
int main() { return f<int>(1) + f(2L); }
