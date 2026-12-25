// ... in a class and in a function, of a constant object, and a value that converts to no such type
int n = 5; const int c = 500; constexpr double d = 3;
enum O : char { o1 = c, o2 = 'a', o3 = true };
enum P : char { p1 = 1.0 };
enum class Q : long { q1 = d, q2 };
enum class R { r1 = nullptr };
enum class T { t1 = R::r1, t2 = 2.5f, t3 = (int) 2.5 };
struct S { enum : short { s1 = 40000 };
  enum E2 { e1 = 1ull << 63, e2 = -1 }; };
void f() { enum A : unsigned char { a1 = 300 };
  enum B : short { b1 = 40000, b2 }; }
enum U { u1 = 18446744073709551615ull, u2 };
enum W { w1 = 9223372036854775807, w2 };
enum X { x1 = 1.0 };
enum Y : char { y1 = n };
