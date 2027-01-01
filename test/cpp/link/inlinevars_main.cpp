#include "inlinevars.h"
int g(); int main() { std::printf("%d %d %d %d %d\n", iv, S::si, T1<int>::v, 0, g()); }
