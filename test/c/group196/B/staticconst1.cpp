struct S {
  static const int a = 2147483647 + 1;
};
struct T { static const long b = 1000000 * 1000000; };
struct U { static const int c = 1 << 40; };
int f();
struct V { static const int d = f(); };
int k = 1 && 5;
int main() { return 0; }
