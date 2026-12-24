void f1(int a[3]);
void f1(int a[4]);
void f2(int a[]);
void f2(int *a);
void f3(int a[3]);
void f3(int *a);
void f4(int a[3], char b[2]);
void f4(int a[], char b[3]) { (void)a; (void)b; }
void f5(int n, int a[n]);
void f5(int n, int a[static 5]);
void f6(int a[2][3]);
void f6(int a[][3]);
void f7(int a[3]);
void f7(int a[3]);
void f7(int a[5]);
void f8(int [3]);
void f8(int [4]);
void f9(int
  a[3]);
void f9(int n[4]
  );
void g1(int n, int a[*]);
void g1(int n, int a[n]) { (void)a; }
typedef int T3[3];
void g2(T3 a);
void g2(int a[3]);
void g2(int a[2]);
