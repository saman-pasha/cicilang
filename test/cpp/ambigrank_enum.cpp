enum E { a, b };
static int f(long) { return 1; }
static int f(unsigned) { return 2; }
int main() {
  return f(b);
}
