void *operator new(decltype(sizeof 0), void *p) noexcept { return p; }
int main() { int a; int *p = new (&a) int(3); return *p - 3; }
