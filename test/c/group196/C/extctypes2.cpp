// 1.6.214: ... of more headers
#include <time.h>
#include <signal.h>
#include <wchar.h>
#include <inttypes.h>
template <class T> struct Tr { T *p; static int n() { return 1; } };
int main() { Tr<mbstate_t> a; Tr<sigset_t> b; Tr<siginfo_t> c; Tr<imaxdiv_t> d; Tr<tm> e; Tr<timespec> f; Tr<stack_t> g; return a.n() - 1; }
