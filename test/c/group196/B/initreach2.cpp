constexpr int a = (1, 2);
constexpr int b[2] = { 1,
  (1, 2) };
const int c = (3, 4);
int d = (5, 6);
struct S {
  static constexpr int e = (1, 2);
  static constexpr int f[2] = { 1,
    (1, 2) };
  static const int g = (1, 2);
  static inline int h = (1, 2);
  static inline const int h2 = (1, 2);
  static int k;
  static const int l;
  static inline int m[2] = { 1,
    (1, 2) };
};
int S::k = (7, 8);
const int S::l = (7, 8);
namespace n { constexpr int a = (1, 2);
  static constexpr int a2 = (1, 2);
  inline constexpr int a3 = (1, 2);
  int a4 = (1, 2); }
template <class T> struct W { static constexpr int e = (1, 2);
  static inline int h = (1, 2);
};
template <class T> constexpr int vt = (1, 2);
constexpr int q = 300 + (1, 2), r = (1, 2) << 3;
void fn() {
  constexpr int a = (1, 2);
  static constexpr int a2 = (1, 2);
  static int a3 = (1, 2);
}
struct S2 {
  static const int a1 = 1 << 2 + 1;
  static const int a2 = (4 == 4, 2);
  static const int a3 = 3 && 4;
  static const bool a5 = 300;
  static constexpr int b1 = 1 << 2 + 1;
  static constexpr int b2 = (4 == 4, 2);
  static constexpr int b3 = 3 && 4;
  static constexpr bool b5 = 300;
  static inline int c1 = 1 << 2 + 1;
  static inline int c2 = (4 == 4, 2);
  static inline int c3 = 3 && 4;
  static inline int c4 = (1, 2);
  static inline bool c5 = 300;
  static inline const int d1 = 1 << 2 + 1;
  static inline const int d2 = (4 == 4, 2);
  static inline const int d3 = 3 && 4;
  static inline const int d4 = (1, 2);
  static inline int d7 = 1 ? 2 : 1 / 0;
  static inline const int d8 = 1 ? 2 : 1 << 40;
  static const int d9 = 1 ? 2 : 1 << 40;
};
template <class T> struct W2 {
  static const int a1 = 1 << 2 + 1;
  static const int a2 = (4 == 4, 2);
  static constexpr int b1 = 1 << 2 + 1;
  static constexpr int b2 = (4 == 4, 2);
  static constexpr int b3 = 3 && 4;
  static inline int c1 = 1 << 2 + 1;
  static inline int c2 = (4 == 4, 2);
  static inline int c3 = 3 && 4;
  static inline int c4 = (1, 2);
};
template <class T> struct W3 { static constexpr int e = (1, 2);
  static const int g = (1, 2);
  static inline int h = (1, 2);
  static constexpr int e2 = 1 ? 2 : (3, 4);
  static inline int h2 = 1 ? 2 : (3, 4);
  static inline int h3 = 1 ? 2 : 3 / 0;
  static constexpr int e4[2] = { (1, 2), 3 };
  static inline int h4[2] = { (1, 2), 3 };
};
struct S3 {
  static inline int d5 = 1 << 40;
  static inline int d7 = (int)2147483648.5 + 1;
  static inline int d8 = 2147483647 + 1;
  static const int d9 = 1 ? 3 : 1 << 40;
  static inline int da = 1 ? 3 : 1 << 40;
  static inline int db = 0 && 1 % 0;
  static inline int dc = 2147483647 + 1 ? 1 : 2;
  static inline long dd = 1000000 * 1000000;
};
int main() { return W<int>::e + W<int>::h + vt<int> + W2<int>::b1 + W2<int>::b2 + W2<int>::a1; }
