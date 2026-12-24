extern "C" int printf(const char *, ...);
namespace N { int a[1] = {4}; }
namespace Q { int a[1] = {40}; }
using namespace Q;
int main() { printf("%d\n", N::a[0]); }
