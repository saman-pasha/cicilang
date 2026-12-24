struct B { [[deprecated]] virtual int v() const { return 1; } virtual ~B() {} [[deprecated]] explicit operator bool() const { return true; } [[deprecated]] int &r(int &x) { return x; }
  [[deprecated]] operator int *() const { return 0; } [[deprecated]] B &operator+=(int) { return *this; } B &operator-=(int) __attribute__((deprecated("no"))) { return *this; } };
[[deprecated]] int &rf(int &p) { return p; }
int f(B *p, B &q, B b, int k) {
  int a = p->v();
  a += q.v();
  a += b.v();
  if (b) a++;
  a += b.r(k);
  int *z = b;
  b += 1;
  b -= 1;
  a += rf(k);
  rf(k) = 2;
  a += p->B::v();
  return a + (z == nullptr); }
