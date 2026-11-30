template <class T> int call(int (*p)(int), T t) { return p(t); }
template <class T> int f(T t) { return call(later, t); }
int later(int x) { return x; }
int main() { return f(1) - 1; }
