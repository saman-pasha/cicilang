struct M { int m(long) { return 1; } int m(unsigned long) { return 2; } };
int main() {
  M o;
  return o.m(3);
}
