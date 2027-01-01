#include <cstdlib>
#include <cstring>
int main() { int a = 1; int b = std::move(a); return b; }
