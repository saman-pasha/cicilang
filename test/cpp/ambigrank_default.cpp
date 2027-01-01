static int f(long, int = 0) { return 1; }
static int f(unsigned long) { return 2; }
int main() {
  return f(3);
}
