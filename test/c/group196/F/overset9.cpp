int g(int a) { return a + 1; }
int g(double a) { return 40; }
int main() {
  g;
  bool c = !g;
  if (g) return 1;
  int (*p)(int);
  return 0;
}
