// an array's initializer that is neither a list nor a string literal of its kind (1.6.196)
int g1[2] = 5;
char g2[3] = 5;
char g3[] = 5;
int g4[] = "ab";
int g5[2][2] = 5;
void f(int n, int *p, int arr[2]) {
  int x[2] = 5;
  char t[] = 5;
  char u[3] = n;
  int v[2] = p;
  int w[2] = arr;
  int y[2] = g1;
  int z[] = g1;
  long l[2] = "ab";
  int q[n] = 5;
  static int s[2] = 5;
}
struct S { int a[2]; } s1 = { 5 };
int main(void) { return 0; }
