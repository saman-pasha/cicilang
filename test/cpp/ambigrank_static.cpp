struct M { static int m(long) { return 1; } static int m(unsigned long) { return 2; } };
int main() {
  return M::m(3);
}
