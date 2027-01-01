// 1.6.214: a nested class's functions are units of recovery, and their errors stand among their holder's
struct A {
  int g() { return nosuch2; }
  struct I {
    int m() { return nosuch1; }
    int n() { return nosuch4; }
    struct J { int p() { return nosuch5; } };
    int q() { int *p = 3; return 0; }
  };
  int h() { return nosuch6; }
  I i;
  A() { nosuch7 = 1; }
};
int k = nosuch3;
int main() { return 0; }
