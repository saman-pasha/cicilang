typedef int A3[3]; typedef A3 B3; using D2 = double[2];
int f();
int main() {
  A3 a = A3();
  int b[3] = B3();
  int c[3] = f();
  A3 d = A3(1, 2);
  D2 e = D2();
  int k = (A3(), 1);
  return a[0] + b[0] + c[0];
}
