struct S { int k; }; template <class T> int g(S &&, T) { return 1; } template <class T> int g(T *, int) { return 2; } int main() { return g(nullptr, 1); }
