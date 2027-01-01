namespace d { int fx(int); } namespace c { int g(const char *); int h() { return fx(2, 3); } }
int main() { return 0; }
