template <class T> T f(T t) { return t + later(); }
int later() { return 1; }
int main() { return f(1) - 2; }
