#include <utility>
extern "C" int printf(const char *, ...);
struct NT { NT() : q(1) {} NT(const NT &o) : q(o.q + 10) {} NT(NT &&o) : q(o.q + 100) { o.q = 0; } int q; }; int take(NT a) { return a.q; }
int main() { printf("%d\n", take(std::move(NT()))); return 0; }
