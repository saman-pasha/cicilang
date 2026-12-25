template <class T> struct Tr { static int n() { return 1; } };
#define D(e) decltype(e)
#define S(e) sizeof(e)
#define N(e) noexcept(e)
#define G() Tr<decltype(i++)>::n()
#define H(t) Tr<t>::n()
int main() { int i = 1;
  D(i = 2) a = i;
  int b = S(i++);
  bool c = N(i++);
  int d = G();
  int e = H(decltype(i++));
  int f = Tr<D(i++)>::n();
  int g = Tr<decltype(i++)>::n();
  return a + b + c + d + e + f + g; }
