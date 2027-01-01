extern "C" int printf(const char *, ...);
struct GP { int k; typedef int (*T)(int); static int h(int x) { return x; } operator T() const { return h; } };
struct IP { int *p; operator int *() const { return p; } };
struct Two { int *p; operator int *() const { return p; } operator int() const { return 7; } };
bool k(bool b) { return b; }
int o(bool) { return 1; }
int o(int *) { return 2; }
int o2(bool) { return 1; }
int o2(const char *) { return 2; }
int p(int (*f)()) { return f(); }
bool kk = GP{1};
bool r(IP i) { return i; }
int main() {
  int n = 0; GP x{1}; IP i{&n}, z{0}; Two t{0};
  bool b = i, c = z; bool d(i); bool e = static_cast<bool>(z);
  printf("%d %d %d %d %d %d\n", k(x), k(i), k(z), p([] { return 3; }), o(i), o2(i));
  printf("%d %d %d %d %d %d %d %d\n", b, c, d, e, kk, r(i), r(z), 1);
  if (i && !z) printf("in %d\n", i ? 1 : 2);
}
