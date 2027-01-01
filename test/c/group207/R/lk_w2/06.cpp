namespace d { int f(int); } namespace c { int g(const char *); } using d::f;
int main() { return c::f(1, 2); }
