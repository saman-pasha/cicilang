namespace n { int f(long) { return 1; } int f(unsigned long) { return 2; } }
int main() {
  return n::f(3);
}
