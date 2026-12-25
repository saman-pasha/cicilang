// ... under the built-in operators
enum class EC { A, B }; enum class E2 { X }; enum U { U0 }; struct S { int a; };
int f1(EC e, E2 g, int p, U u, int *q, int arr[], double d) {
  p += e;
  p = p + e;
  p = e + 1;
  p = e == 1;
  p = e == g;
  p = e < u;
  p = e | EC::B;
  p = !e;
  p = -e;
  p = ~e;
  if (e) p = 1;
  while (e) ;
  p = e ? 1 : 2;
  p = e && p;
  p = p || e;
  e++;
  ++e;
  p = arr[e];
  q = q + e;
  p = d * e;
  e = 1;
  e = g;
  e = u;
  p = *e;
  bool b = e == EC::A && e != EC::B && e < EC::B;
  p = e << 1;
  p <<= e;
  e |= EC::A;
  e = EC(1);
  e = (EC)p;
  p = int(e);
  return b;
}
