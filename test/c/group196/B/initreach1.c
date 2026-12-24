int d5 = 0 && (1 << 40);
int d6 = 1 || 1 / 0;
int dc = 1 && 1 << 40;
int k;
void f(void) {
  static int s = 1 ? 2 : 1 / 0;
  static int s2 = 1 || (3, 4);
  static int s3 = !1 == 2;
  int l = 1 ? 2 : 1 / 0;
  static int s4 = (3, 4);
  k = 1 << 40;
  static int s5 = 1 << 40;
}
int r[2];
void f9(void) {
  static int s = 1 ? 2 : 1 / 0;
  static int s2 = 1 || (3, 4);
}
void g9(void) { static int s2 = 1 || (3, 4); }
void h(void) {
  static int s = 1 ? 2 : 1 / 0;
  int l = 1 ? 2 : 1 / 0;
  k = 1;
}
void h1(void) { static int s = 1 ? 2 : 1 / 0; k = 1; }
void h2(int i) { k = 1; static int s = 1 ? 2 : 1 / 0; k = 2; }
void h3(int i) { if (i) k = 1; static int s = 1 ? 2 : 1 / 0; k = 2; }
void h4(int i) { if (0) k = 1; static int s = 1 ? 2 : 1 / 0; k = 2; }
void h5(int i) { k = 1 ? 2 : 1 / 0; static int s = 1 ? 2 : 1 / 0; }
void h6(int i) { k = 1 ? 2 : 1 / 0; }
void h7(int i) { int l = 1 ? 2 : 1 / 0; }
void h8(int i) { int l = 1 ? i : 1 / 0; static int s = 1 || (3, 4); static int s7 = 0 && (3, 4); }
void h9(int i) { while (i--) k = 1; static int s = 1 || (3, 4); static int s7 = 0 && (3, 4); }
void ha(int i) { static int s[2] = { 1 || (3, 4), 1 ? 2 : 3 / 0 }; i = 1; }
int d7 = 1 ? 2 : 1 / 0;
int d8 = 1 ? 2 : 1 << 40;
int d9 = 0 ? 1 << 40 : 7;
int da = 1 ? 7 : (4, 2);
int db = 1 || (4 == 4, 2);
int e1[2] = { 1 ? 2 : 1 / 0, 0 ? 1 / 0 : 3 };
struct P { int a, b; } e2 = { 1 ? 2 : 1 / 0, 1 || (3, 4) };
int main(void) { return 0; }
