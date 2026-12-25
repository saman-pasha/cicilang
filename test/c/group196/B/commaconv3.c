int f(int k) {
  int a = (k, 4.5);
  int b = (k, (k, 4.5));
  int c = (k, k, 4.5);
  signed char d = (k, (k, 300));
  signed char e = (k, (k, k, 300));
  signed char g = (k, k, k, 300);
  return a + b + c + d + e + g; }
void h(int k, int j) {
  signed char a = (k, j, 300);
  signed char b = (k, (j, 300));
  signed char c = ((k, j), 300);
  signed char d = (k, j ? 300 : 1);
}
int main(void) { return 0; }
