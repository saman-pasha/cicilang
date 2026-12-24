int g(void);
char h(int n) { return n ? 300 : 2; }
void k(char c);
struct S { int a; S(int x) : a(x) {} char c() { return a ? 300 : 1; } };
int main(int n, char **v) {
  char a = 1 ? 5 : 300;
  char b = 0 ? 300 : 7;
  char c = n ? (n > 3 ? 400 : 1) : 500;
  char d = (g(), n ? 1 : 300);
  char e = n ? 300 : g();
  k(n ? 300 : 1);
  char f = n ? 2 : 300;
  char i = n && 300;
  short s = n ? 70000 : 'c';
  unsigned char u = n ? -1 : 256;
  unsigned q = n + 2;
  char j = 1;
  c = (n ? 300 : 1) + 0;
  int z = n ? 3.5 : 1;
  return a + b + c + d + e + f + i + s + u + q + j + h(1) + z;
}
