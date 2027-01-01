int f(int a, int b, int x) { int r = 0;
  r += (x * 0) ? (1 << 40) : 0;
  r += (a && x * 0) ? (1 << 41) : 0;
  r += (a && b && x * 0) ? (1 << 42) : 0;
  r += (x * 0 && a) ? (1 << 43) : 0;
  r += (a || (x | 1)) ? 0 : (1 << 44);
  r += a && x * 0 ? (1 << 45) : 0;
  r += (x | 1) ? 0 : (1 << 46);
  r += (x & 0) ? (1 << 47) : 0;
  return r; }
int h1(int a, int b) { const int z = 0; int r = a && b && z && (1 << 40); return r; }
int h2(int a, int b) { const int z = 1; int r = a && b && z && (1 << 40); return r; }
int h3(int a, int b) { const int z = 1; int r = a || b || z || (1 << 40); return r; }
int h4(int a, int b) { const int z = 1; int r = z || (1 << 40); return r; }
int h5(int a, int b) { const int z = 0; int r = z && (1 << 40); return r; }
