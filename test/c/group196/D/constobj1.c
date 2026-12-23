/* a const object of a constant initializer is its value in a conversion, and no constant of a comparison (1.6.196) */
const int G = 32768; static const long GL = 1l << 40; extern const int EX; const int NI; const double D = 1e10; const unsigned U = 4000000000u;
void t(short); 
short r(void) { return G; }
int f(int n) {
  const int K = 32768;
  short a = K;
  short b = G;
  int c = GL;
  short d = EX;
  short e = K + 1;
  const int V = n;
  short g = V;
  int h = D;
  t(K);
  a = K;
  a += K;
  char x[] = { K, 1 };
  const int K2 = K * 2;
  short i = K2;
  unsigned char uc = K - 32768;
  volatile const int W = 70000;
  short j = W;
  int k = U;
  unsigned m = -K;
  short q = n ? K : 1;
  switch (a) { case 1: break; }
  if (a == G) return 1;
  if (uc > K) return 2;
  return a + b + c + d + e + g + h + x[0] + i + uc + j + k + m + q;
}
