extern "C" int printf(const char *, ...);
int g = 7;
int ex = 3;
int z() {
  int h(int);
  extern int ex;
  int &r = g;
  auto a = [] { return r; };
  auto b = [] { return h(2) + ex; };
  static int arr[2] = {4, 5};
  int (&ra)[2] = arr;
  auto c = [] { return ra[1]; };
  return a() + b() + c();
}
int h(int k) { return k * 2; }
int main() { printf("%d\n", z()); }
