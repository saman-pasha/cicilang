namespace d { int f(int); } namespace c { int g(const char *); int h() { return ::f(2); } }
int main() { return 0; }
