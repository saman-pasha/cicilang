// a for's second declaration after a comma, its condition and its step left to what follows (1.6.214)
void g(int); int a[9];
void f1(int n) {
  for (int i = 0, int j = 1;
       i < 2
       ;
       i++) {
    a[i] = j;
  }
  n = z1; n = z2;
}
void f2(int n) {
  for (int i = 0, int j = 1;
       i < 2
       ;
       n++) {
    a[i] = j;
  }
  n = z1; n = z2;
}
void f3(int n) {
  int i;
  for (int k = 0, int j = 1;
       i < 2
       ;
       i++, j++) {
    a[i] = j;
  }
  n = z1; n = z2;
}
void f4(int n) {
  int i;
  for (int k = 0, int j = 1;
       k != 2
       ;
       g(k), k++)
    a[i] = j;
  n = z1; n = z2;
}
void f5(int n) {
  for (int i = 0; int j = 1; i++) {
    a[i] = j;
  }
  n = z1; n = z2;
}
void f6(int n) {
  for (int i = 0; i < 3; int j = 1) {
    a[i] = j;
  }
  n = z1; n = z2;
}
