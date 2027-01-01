/* a block's typedef is its block's (C17 6.2.1/4): its name after the block */
typedef long W;
int f1(void) { { typedef int T; T y = 1; }
  T x; return 0; }
int f2(void) { { typedef int T; }
  T *x; return 0; }
int f3(void) { { typedef int T; T y = 1; }
  const T x = 1; return 0; }
int f4(void) { for (int i = 0; i < 2; i++) { typedef int T; T y = i; }
  for (T k = 0; ; ) return 0; }
int f5(void) { { typedef int W; W y = 1; }
  W x = 1; { W z = 2; typedef char W; W w = 3; x += z + w; } return (int) x; }
int f6(int k) { int r = ({ typedef int T; T a = k; a; }); L: ; typedef long V; V v = r; if (v > 3) goto L; return (int) v; }
