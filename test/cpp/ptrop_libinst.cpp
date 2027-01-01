#include <memory>
long l = 4;
int main() { int b[4]; int *p = b + 3; return (int)(p - std::addressof(l)); }
