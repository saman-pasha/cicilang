// CONSTEXPR MEMBERS WITH NO INITIALIZER, EACH SAID (1.6.219)
struct S { static constexpr int a; static constexpr int b;
  static constexpr double c;
  static constexpr int d = 4;
};
template <class T> struct Q { static constexpr T e; static constexpr int f; };
int main() { return S::d; }
