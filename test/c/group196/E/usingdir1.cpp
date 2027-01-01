namespace a { inline namespace c { int h() { return 3; } } int q(char) { return 5; } } namespace d { int h(long, long) { return 6; } } using namespace a::c; using namespace d; int h(int) { return 4; } using namespace a; int q(int, int) { return 7; }
int main() { return h() + h(1) * 10 + h(1L, 2L) * 100 + q('a') + q(1, 2) - 3 - 40 - 600 - 12; }
