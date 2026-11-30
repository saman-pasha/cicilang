template <class T> struct W { int g(T t) const { return later(t); } };
int later(int x) { return x; }
int main() { W<int> w; return w.g(1) - 1; }
