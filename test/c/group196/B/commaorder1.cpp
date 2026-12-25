int a = (3, 4) && 5;
int b = 3 && (4 == 4, 5);
int c = 3 && (4, 5);
int d = (1, 2) + (1 << 2 + 1);
int e[3] = { 3 && (4 == 4, 5), (3, 4), 3 && 4 };
int e2[3] = { (3, 4),
  3 && 4,
  (4 == 4, 5) };
char h = (1, 300);
int n = (1, 2) == 0 && !1 == 2;
void f() { static int a = (3, 4) && 5; static int c = 3 && (4, 5);
  static char h = (1, 300);
  static int e2[3] = { (3, 4),
   3 && 4,
   (4 == 4, 5) };
}
int main() { return 0; }
