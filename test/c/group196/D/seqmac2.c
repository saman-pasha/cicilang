#define ID(x) x
#define P(a, b) (a + b)
#define INC i++
int g(int i) {
  int a = ID(i++) + i;
  a += ID(i++ + i);
  a += P(i++, i);
  a += i + ID(i++);
  a += P(INC, i);
  a += ID(i) + ID(i++);
  a += P(ID(i++), ID(i));
  a += INC + INC;
  return a;
}
