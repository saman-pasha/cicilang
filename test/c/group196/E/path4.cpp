// decltype((n::m)) and references in a namespace
#include <cstdio>
namespace n { int m = 7; decltype(auto) nm = (m); decltype((m)) n2 = m; int &n3 = m; int &n4 = n3; }
int main() { n::nm = 5; printf("%d ", n::m); n::n2 = 6; printf("%d ", n::m); n::n3 = 8; printf("%d ", n::m); n::n4 = 9; printf("%d\n", n::m); }
