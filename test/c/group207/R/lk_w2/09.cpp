namespace d { int fx(int); int v; } namespace c { int g(const char *); int h() { return v; } }
int main() { return d::fx; }
