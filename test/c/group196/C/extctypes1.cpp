// 1.6.214: the C library's typedefs, in an extern "C" block of its headers, as a template's argument
#include <stdlib.h>
template <class T> struct Tr { T *p; static int n() { return 1; } };
int main() { Tr<lldiv_t> a; Tr<wchar_t> b; Tr<uint> c; Tr<random_data> d; Tr<fd_set> e; Tr<int64_t> f; Tr<locale_t> g; Tr<ldiv_t *> h; Tr<const div_t> i; return a.n() - 1; }
