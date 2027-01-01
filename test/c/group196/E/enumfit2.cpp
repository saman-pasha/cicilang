enum A : char { a = 1000 };
enum B : short { b = 40000 };
enum C : signed char { c = 128 };
enum class D : signed char { d = 128 };
enum E : signed char { e = 300 };
enum F : int { f = 3000000000 };
enum G : signed char { g = -200 };
enum H : signed char { h = 100 + 28 };
enum I : signed char { i = (130) };
enum J : signed char { j = 0x80 };
enum K : unsigned char { k = 256 };
enum L : int { l = 0xffffffff };
enum N : signed char { n = 255u };
enum O : signed char { o = 128L, o2 };
enum P : unsigned char { p = -1, p2, p3 };
enum Q : signed char { q = 'a' * 2 };
enum R : short { r = 1 ? 40000 : 2 };
int main() { return 0; }
