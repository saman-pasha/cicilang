int g; int fn(int);
int s1(int x) { x = x ) 1; return x; }
int s2(int x) { x = x ] 1; return x; }
int s3(int x) { x = x ] ; return x; }
int s4(int x) { x ] = 1; return x ) 2; }
int s5(int x) { x ) = 1; return x ] 2; }
int s6(int x) { int y = x ) 1; return x; }
int s7(int x) { undecl1 ) 1; fn(x)) x; return x; }
int s8(int x) { x = x]; x = x] ; if (x)) x = 2; return x]; }
int s9(int x) { x = x : 1; x = x :: 1; x = x ? 1 : 2 : 3; return x; }
int t1(int x) { x = 1; ) x = undecl2; return 2; }
int t2(int x) { x = 1; ] x = undecl2; ] return 2; }
int t3(void) { if (1) ) return undecl; }
int t4(void) { return 1 ; ) }
int u2(void) { return undecl3; }
