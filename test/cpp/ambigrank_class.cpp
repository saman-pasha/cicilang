struct S { int a; };
static int f(S, long) { return 1; }
static int f(S, unsigned long) { return 2; }
int main() {
  return f(S{1}, 3);
}
