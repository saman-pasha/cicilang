/* a side effect in a _Generic's controlling expression that a macro writes says nothing (1.6.218) */
int printf(const char *, ...);
#define T(e) _Generic((e), int: 1, default: 0)
#define T2(e) _Generic(e, int: 1, default: 0)
#define S(e) sizeof(e)
static int g;
int main(void) {
  int a = T(g++);
  int b = T2(g++);
  int c = (int)S(g++);
  int d = T(__atomic_fetch_add(&g, 1, 0));
  int e = T2(__atomic_fetch_add(&g, 1, 0));
  int f = _Generic((g++), int: 1);
  return a + b + c + d + e + f;
}
