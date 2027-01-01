// C++'S COMPOUND LITERALS THAT NARROW (1.6.219)
struct P { int x; unsigned char y; };
struct Q { int a[2]; P p; };
void u(const int *);
int main() {
  int n = 3;
  unsigned char c = (unsigned char){300};
  c = (unsigned char){n};
  int k = (int){2.5};
  P p = (P){1, 300};
  P q = (P){1, 200};
  u((int[]){1, 2.5});
  Q r = (Q){{1, 2}, {3, 256}};
  float f = (float){1.5};
  return c + k + p.x + q.x + r.a[0] + (int)f;
}
