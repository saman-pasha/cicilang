extern "C" int printf(const char *, ...);
namespace n { long f(unsigned long a) { return (long)a * 2; } long f(const char *) { return 1; } template <class T> T g(T a) { return a + 1; } }
int main() { long f = n::f(sizeof f); int g = n::g(sizeof(g)); auto h = [&] { long f = n::f(sizeof(f) + 1); return f; }(); printf("%ld %d %ld\n", f, g, h); }
