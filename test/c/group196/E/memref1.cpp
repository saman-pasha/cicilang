extern "C" int printf(const char *, ...);
enum class F { a = 3, b };
struct HA { int b = 2; int &gb() { return b; } int *pb() { return &b; } int vb() { return b; } int &gt() { return this->b; } auto ab() { return b; } int inc() { b += 1; return ++b; } };
struct HB : HA { int &gb2() { return b; } }; template <class T> struct HC { T a = 7; T &ga() { return a; } T va() const { return a; } };
int main() { HA h; HB g; HC<int> c; printf("%d %d %d %d %d %d\n", h.gb(), *h.pb(), h.vb(), h.gt(), h.ab(), h.inc()); printf("%d %d %d\n", g.gb2(), c.ga(), c.va()); int b = 9; int &r = b; printf("%d\n", r); return 0; }
