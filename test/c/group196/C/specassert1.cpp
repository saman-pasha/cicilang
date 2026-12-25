// 1.6.214: the static assertions of an explicit specialization are a class's, whether anything uses it or not, with no note of an instance
template <class T> struct Q { T t; };
template <> struct Q<char> {
  struct I {
    static_assert(sizeof(int) == 1);
    int k;
  };
  I i;
  static_assert(sizeof(I) == 9);
  int k;
};
int f() { Q<char> q; return q.k + q.nosuch; }
template <> struct Q<short> {
  static_assert(sizeof(int) == 2);
  int k;
};
int main() { return 0; }
