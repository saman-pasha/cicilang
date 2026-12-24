namespace a { inline namespace c { int h() { return 3; } } } using namespace a::c; int h(int) { return 4; } int k(int x) { return h(x); } int main() { int (*g)(int) = h; return h() + g(1) - 7; }
