#include <cstddef>
__attribute__((regparm(9))) std::size_t f(int a);
std::size_t g(int a) __attribute__((alloc_size(4)));
__attribute__((sentinel)) std::size_t h(int a);
std::size_t __attribute__((sentinel)) k(int a);
namespace n { typedef int I; }
__attribute__((sentinel)) n::I h2(int a);
n::I __attribute__((sentinel)) h3(int a);
n::I __attribute__((sentinel)) o1;
__attribute__((stdcall)) n::I o2;
int main() { return 0; }
