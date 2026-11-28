static int f(long) { return 1; }
static int f(const unsigned long &) { return 2; }
int main() {
  return f(3);
}
