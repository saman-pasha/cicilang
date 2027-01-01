int g(int a) { return a; }
int f() {
  int n = 0;
  do {
    n++;
  } while (g("x") < 3);
  return n;
}
int main() { return f(); }
