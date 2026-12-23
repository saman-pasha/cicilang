#define ID(x) x
#define P(a, b) (a + b)
#define ID2(x) ID(x)
#define TWICE(x) ((x) + (x))
#define MAX(a, b) ((a) > (b) ? (a) : (b))
int g(int i, int j) {
  int a = ID(i) + i++;
  a += i + ID(i++ + i);
  a += ID(i++ + j) + i + ID(i);
  a += P(i, i++);
  a += P(i++, j) + i;
  a += i++ + P(j, i);
  a += ID2(i++) + i;
  a += TWICE(i++);
  a += MAX(i++, j) + i;
  a += ID(i++ + i) + i;
  a += ID((i++) + j +
     i);
  return a;
}
