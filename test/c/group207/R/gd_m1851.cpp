struct S { template <class T> int f(T) { return 1; } template <class T> int f(T &&) { return 2; } }; int main() { S s; return s.f(1); }
