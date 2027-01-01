template <class T> int f(T t) { return later(1) + t; }
int later(int x) { return x + 1; }
int main() { return f(0) - 2; }
