int gf(void);
int a1(void) { char s[4]; return sizeof(s && 1); }
int a2(void) { char s[4]; return sizeof(1 || s); }
int a3(void) { return sizeof(!gf); }
int a4(void) { char s[4]; return sizeof(s ? 1 : 2); }
int a5(void) { char s[4]; return sizeof(!s ? 1 : 2); }
int a6(void) { int x; return sizeof(&x && 1) + sizeof(!&x); }
int a7(void) { char s[4]; return _Generic(!s, int: 1); }
int a8(void) { char s[4]; __typeof__(!s) k = !s; return k; }
int a9(void) { int x; return sizeof(&x ? 1 : 2); }
