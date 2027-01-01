static int f(bool) { return 1; }
static int f(long) { return 2; }
int main() {
  return f(3);
}
