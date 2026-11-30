template <class T> int f(T t) { return later(t); }
int later(int x) { return x; }
int main() { return f(1) - 1; }
