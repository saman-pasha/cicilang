struct S {
  static const int a = 2147483647 + 1;
};
struct T { static const long b = 1000000 * 1000000; };
struct U { static const int c = 1 << 40; };
int f();
struct V { static const int d = f(); };
int k = 1 && 5;
struct W0 { static inline const int a = f(); static const double d; };
struct W1 { static inline int hh[2] = { 2147483647 + 1, 2 }; };
struct W2 { static inline int hi[2] = { 1, 1 << 40 }; };
int main() { return 0; }
