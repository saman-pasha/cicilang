static int f(long, int) { return 1; }
static int f(unsigned long, int) { return 2; }
int main() {
  return f(3, 4);
}
