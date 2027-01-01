static int f(float) { return 1; }
static int f(double) { return 2; }
int main() {
  return f(3);
}
