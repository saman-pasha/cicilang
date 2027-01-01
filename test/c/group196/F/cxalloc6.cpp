constexpr int leak2() { int *p = new int(1); return *p; }
int main() { return leak2(); }
