int a2(int x, int y) {
  int a[2][1] = {
    { x,
      y },
    { y,
      x } };
  return a[0][0];
}
int main(void) { return a2(1, 2); }
