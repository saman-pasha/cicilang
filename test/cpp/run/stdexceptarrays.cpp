// sizeof and alignof of arrays of libc++'s exception classes that nothing else names (1.6.70): each array's element class
// is loaded as a header's class, which 1.6.69's copy NB2 broke with no fixture to tell
#include <cstdio>
#include <stdexcept>
int main() { std::printf("%zu %zu %zu\n", sizeof(std::overflow_error[3]), alignof(std::underflow_error[2]), sizeof(std::range_error[1][2])); return 0; }
