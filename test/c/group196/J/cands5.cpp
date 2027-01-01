// a construction of a class that no constructor makes, each form
struct K { K(int, int); };
struct M { K k; M() : k(1) { } };
int n(K &t) {
  K *p = new K(t);
  K r = K(1);
  new K(1);
  K s{1};
  K u = 1;
  K *z = new K;
  K *w = new K[2];
  K a[2];
  K c = {1};
  const K &aa = K(1);
  return 0;
}
