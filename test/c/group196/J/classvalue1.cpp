// a class's value where a scalar is taken, in clang++'s words
struct S { int a; S *n; }; struct K { K(int a); int v; }; struct Kx { explicit operator bool(); }; struct Ki { operator int(); }; struct Kp { operator int *(); }; struct Kn { void operator!(); Kn operator-(); };
int f1(int p, S so, K k, Kx x, Ki i, Kp kp, Kn n) {
  if (k) ;
  if (so) ;
  for (; k; ) ;
  do ; while (k);
  if (!k) ;
  if (!so) ;
  bool b = k;
  bool b2 = so;
  bool b4(x);
  bool b5 = i, b6 = kp;
  if (k && p) ;
  if (p || so) ;
  p = k ? 1 : 2;
  p = so ? 1 : 2;
  p = -k;
  p = ~k;
  p = +so;
  p = -x;
  p = -i;
  p = *k;
  p = *so;
  p = *kp;
  switch (k) { default: ; }
  switch (so) { default: ; }
  switch (i) { default: ; }
  int y = k;
  int z = i;
  double d = so;
  p = k;
  p = x;
  k++;
  --so;
  return k;
}
bool f2(K k) { return k; }
bool f3(S s) { return s; }
