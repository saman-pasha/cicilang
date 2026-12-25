extern "C" int printf(const char *, ...);
struct Tag { int v; operator int() const { return v; } };
struct Plain { int x; Plain(int a) : x(a) {} Plain(const char *) : x(7) {} };
struct Base { int b; Base(int k) : b(k) {} }; struct Der : Base { Der() : Base(3) {} };
struct Any { int k; template <class T> Any(T t) : k(sizeof t) {} };
struct FromB { int z; FromB(const Base &b) : z(b.b) {} };
Base g1 = Der{}; Any a1 = Tag{2}; FromB f1 = Der{};
Plain p1 = "x";
int main() { printf("%d %d %d %d\n", g1.b, a1.k, f1.z, p1.x); }
