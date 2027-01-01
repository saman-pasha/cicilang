/* a class's words in the order that clang reads the class (1.6.196) */
struct Q {
  int m = 2.5;
  static constexpr signed char k = 301;
  static const int k2 = 3.5;
  int f() { signed char c = 302; return c; }
  int n = 4.5;
};
int main() { Q q; return q.m; }
