template <int N> int f() { return f<N + 1>(); }
int main() { return f<0>(); }
int g() { return nope; }
