struct P { int a, b; }; struct K { int a; K(int); ~K(); };
int f1(P p, int i) {
  int a, a; int j = 1, j = 2;
  return 1;
}
int f2(P p, int i) {
  auto [h, h] = p;
  return 1;
}
int f3(P p, int i) {
  int q; auto [q, r] = p;
  return 1;
}
int f4(P p, int i) {
  auto [s, t] = p; int s;
  return 1;
}
int f5(P p, int i) {
  for (int i = 0, i = 1; ; ) break;
  return 1;
}
int f6(P p, int i) {
  if (int z = 1; int z = 2) { }
  return 1;
}
int f7(P p, int i) {
  static int w, w; P x, x;
  return 1;
}
int f8(P p, int i) {
  for (int i = 0; i < 2; i++) { int i; }
  return 1;
}
int f9(P p, int i) {
  while (int k = i) { int k; }
  return 1;
}
int f10(P p, int i) {
  switch (int m = i) { case 1: int m; }
  return 1;
}
int f11(P p, int i) {
  try { int e; } catch (int e) { int e; }
  return 1;
}
int f12(P p, int i) {
  if (int y = 1) { } else { int y; }
  return 1;
}
int f13(P p, int i) {
  if (auto [u, v] = p; u) { int u; }
  return 1;
}
int f14(P p, int i) {
  int c = 1; int c = 2; int d = c; char d = 1;
  return 1;
}
int fz(P p, int i) {
  K a(1), a(2);
  int b; K b(1);
  K c(1); int c;
  auto [h, h] = p;
  int q; auto [q, r] = p;
  auto [s, t] = p; int s;
  auto &[u, v] = p; int v;
  int w; auto &[w, x] = p;
  return 1;
}
