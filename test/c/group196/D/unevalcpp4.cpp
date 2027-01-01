template <class T> struct Tr { static int n() { return 1; } };
#define T(e) Tr<decltype(e)>::n()
int main() { int i = 1;
  T(i = 2);
  T(i++);
  Tr<decltype(i++)>::n();
  decltype(i++) j = 1;
  Tr<decltype(i = 3)> k;
  int m = T(++i) + Tr<decltype(++i)>::n();
  decltype(i = 3) q = i;
  return sizeof(i++) + sizeof(decltype(i++)) + T(i--); }
