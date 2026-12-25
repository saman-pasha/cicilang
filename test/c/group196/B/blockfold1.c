int g(char); int k; const int n = 3;
void f(void) {
  int a[1 || g(3)] = { 1 };
  int c[1 ? 2 : k] = { 1 };
  static int d[1 || k];
  int e[n] = { 1 };
  int h[(1, 2)] = { 1 };
  int i[1 || k] = { 1 };
  char s[1 ? 4 : k] = "abc";
}
int main(void) { return 0; }
