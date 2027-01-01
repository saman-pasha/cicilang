// a division by zero in the initializer of a static object is the run time's, and a constant condition's arm alone is asked (1.6.214; [expr.mul]/4)
extern "C" int printf(const char *, ...);
int f() { return 4; }
int d = 1 / 0;
int e = 1 % 0;
double g = 1 / 0;
namespace n { int h = 3 / 0; }
struct T { static int q; };
int T::q = 7 / 0;
extern int x;
int rd() { return x; }
int early = rd();
int x = 1 ? 3 : f();
int y = 0 ? 1 : f();
bool q = 0 && f();
struct P { int a, b; };
P p = { 1 / 0, 3 };
P pp[2] = { { 1, 2 }, { 3, 4 / 0 } };
int arr[3] = { 1, 2 / 0, 3 };
int main() {
  static int z = 9 / 0;
  (void)z;
  printf("%d %d %d %d %d %d %d %d\n", early, x, y, q, p.b, pp[1].a, arr[0], arr[2]);
  return 0;
}
