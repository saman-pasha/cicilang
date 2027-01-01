// A CLASS'S OWN FAULTS BEFORE THE ERRORS OF ITS BODIES (1.6.219)
struct S2 {
  int m{2.5};
  S2() {}
  S2(int);
  int f() { return zz; }
  int g(int k = "a");
  int h() { return yy; }
  int n{3.5};
};
int main() { S2 s; return s.m; }
struct S3 { int m{2.5}; S3() {} int f() { return zz; } int n{1.5}; };
int k3() { S3 s; return s.n; }
struct S4 { int m = "a"; S4() {} int f() { return zz; } };
