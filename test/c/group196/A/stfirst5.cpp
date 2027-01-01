// (1.6.218) a function that an earlier declaration makes static, defined with no static
static int f8(int);
int f8(double) { return 2; }
int f8(int a) { return a + 1; }
namespace n { static int g(int); }
int n::g(int a) { return a; }
namespace { int h(int); }
int h2(int);
namespace { int h(int a) { return a; } }
static inline int k(int);
int k(int a) { return a; }
template <class T> static T t(T);
template <class T> T t(T a) { return a; }
extern "C" { static int c1(int); int c1(int a) { return a; } }
int main() { return f8(1) + n::g(1) + h(1) + k(1) + t(1) + c1(1) + f8(1.0) - 9; }
