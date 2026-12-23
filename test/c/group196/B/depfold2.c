int f(void) __attribute__((deprecated));
int v __attribute__((deprecated));
struct M { int o __attribute__((deprecated)); };
struct __attribute__((deprecated)) D { int a; };
typedef int OT __attribute__((deprecated));
#define TY(x) __typeof__(x)
int g(int x);
int h(int x) __attribute__((deprecated));
int main(void) {
  struct M m = { .o = 0 };
  __typeof__(v) a = 1;
  __typeof__(f()) b = 2;
  __typeof__(m.o) c = 3;
  __typeof__(OT) d = 4;
  TY(v) e = 5;
  int i = _Generic(v, int: 1, default: 2);
  int j = _Generic(f(), int: g, default: h)(1);
  int k = _Generic(1.5, int: g, default: h)(1) + _Generic(1, int: v, default: f());
  return a + b + c + d + e + i + j + k;
}
__attribute__((deprecated)) int dd(void) { __typeof__(v) a = 1; return a + _Generic(v, int: 1); }
