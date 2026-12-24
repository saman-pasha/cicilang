template <class T> T g(T x) { return x; } int h(int x) { return x; } int h(long) { return 1; }
int main() { int (*g)(int) = ::g; int (*h)(int) = ::h; int (*const g2)(int) = &::g<int>; return g(1) + h(2) + g2(3); }
