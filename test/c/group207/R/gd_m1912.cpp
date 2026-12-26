struct A { int x, y; }; template <class T> int g(T, int); int main() { return g(1, {3, 4}); }
