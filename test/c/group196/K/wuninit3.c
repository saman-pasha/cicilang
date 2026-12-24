int c(void);
int e1(int k, int m) { int a; if (k && m) a = 1; return a; }
int e2(int k, int m) { int a; if (k || m) a = 1; return a; }
int e3(int k, int m) { int a; if (!(k && m)) a = 1; return a; }
int e4(int k, int m) { int a; if (k && (m || c())) a = 1; return a; }
int e5(int k, int m) { int a; if (k) if (m) a = 1; if (c()) c(); return a; }
int e6(int k,
  int m) { int a; if (k &&
     m) a = 1;
  return a; }
