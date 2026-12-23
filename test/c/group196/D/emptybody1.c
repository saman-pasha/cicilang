// an if's empty body after a refused condition (1.6.196)
struct S { int a; };
void f(struct S n) {
  while (zz) ;
  while (n) ;
  while (n.b) ;
  if (zz) ;
  if (n) ;
  for (; zz; ) ;
  for (; n; ) ;
  for (int i = 0; i < 3; i++) ;
  while (n + 1) ;
}
