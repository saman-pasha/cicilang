void f(void) {
  static int a = (3, 4) && 5; static int c = 3 && (4, 5);
  static int e2[3] = { (3, 4),
   3 && 4,
   (4 == 4, 5) };
  static int g = (4 == 4, 5);
  static int h = 3 && 4;
}
void g(int i) {
  int m[(4 == 4, 5)];
  int m2[(4, 5)]; int m3[3 && 4];
  switch (i) { case (4 == 4, 5): break; case 3 && 4: break; }
}
void h(void) { static int a = (3, 4) && 5; static int c = 3 && (4, 5);
  static char h = (1, 300);
  static int d = 3 && 4;
}
void h1(void) {
  static int a = (3, 4) && 5; static int c = 3 && (4, 5);
  static char h = (1, 300);
  static int d = 3 && 4;
}
void h2(void) {
  static int l = (1, 1 << 40);
  static char i[2] = { (1, 300), 300 };
  static int m = (1, 2147483647 + 1);
}
int m = (1, 2147483647 + 1);
int main(void) { return 0; }
