void f(int p) {
  const int n = 3; const int m = p; int q = 3; const int n2 = n + 1; static const int s = 4; const volatile int v = 3; const double d = 2.5; const unsigned char uc = 260; register const int r = 2; const enum { EA = 5 } en = EA;
  int a1[n] = { 1 };
  int a2[n2] = { 1 };
  int a3[s] = { 1 };
  static int a4[n];
  int a5[(int)d] = { 1 };
  int a6[uc] = { 1 };
  int a7[r] = { 1 };
  int a8[en] = { 1 };
  int a9[n];
  { const int n = 5; int b1[n] = { 1 }; }
  int b2[n][2] = { { 1 } };
  char b3[n + 1] = "abc";
  struct L { int x[n]; } l;
}
int main(void) { return 0; }
