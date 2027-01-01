int f(void) { const int n = 4;
  struct S { int a[n]; };
  return 0; }
int g(void) { const int n = 4;
  struct { int a[n]; } s;
  return sizeof s; }
int h(void) { const int n = 4;
  return sizeof(struct { int a[n]; }); }
int k(void) { const int n = 4; union U { int a[n]; char c; }; union U u;
  return sizeof(u); }
