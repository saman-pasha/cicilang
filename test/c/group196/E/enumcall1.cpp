extern "C" int printf(const char *, ...);
constexpr int four() { return 4; }
enum class H { u = four() }; enum class M { u = four() + 1 };
enum class K { a = four(), b, c = b + four() }; 
int main() { printf("%d %d %d %d\n", (int) H::u, (int) M::u, (int) K::b, (int) K::c); }
