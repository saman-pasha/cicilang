static int f(int k) {
  if (k) {
    U q = 0;
    return q != 0;
  }
  return 0;
}
int main() { return f(1); }
