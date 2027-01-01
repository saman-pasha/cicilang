enum class A : unsigned char { mm, m = 1000 };
enum E : signed char { a = 127, b = -129 };
enum F : unsigned { c = -1 };
enum G : short { d = 32767, e };
enum class H : bool { f, t = 2 };
constexpr long long K = 1LL << 40; enum J : int { j = K, j2 = 5 };
enum L : unsigned char { l1 = 255, l2, l3 };
struct M { enum N : char { n = 200 }; enum : unsigned char { o = 'a' + 200 }; };
enum P : int { p = 1.5 };
enum class Q : int { q = 2.0 };
enum R : unsigned { r = 4294967295u, r2 };
void f() { enum W : signed char { w = 128 }; }
enum class Z : A { };
enum class Y : unsigned char { y = (unsigned char)300, y2 = true, y3 = 'c' };
enum X : bool { x = 5 > 3, x2 = 1, x3 };
int main() { return 0; }
