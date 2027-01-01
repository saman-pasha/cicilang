enum class A : unsigned char { a = 1.5 };
struct S { int k; }; constexpr S s{3};
enum B : int { b = s.k, b1 = nullptr };
enum class Z : A { };
enum Y : float { };
enum W : S { };
int main() { return 0; }
