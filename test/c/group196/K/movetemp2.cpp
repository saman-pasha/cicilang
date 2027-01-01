#include <utility>
extern "C" int printf(const char *, ...);
struct PO { int a; }; PO mp() { return PO{3}; } int tk(PO p) { return p.a; }
int main() { PO y = std::move(mp()); printf("%d %d\n", y.a, tk(std::move(mp()))); return 0; }
