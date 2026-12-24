__attribute__((warn_unused_result)) int f(void);
__attribute__((const)) int k(int);
int g(void);
int a1(int c) { c ? f() : 2; return 0; }
int a2(int c) { ({ f(); }); return 0; }
int a3(int c) { c && f(); return 0; }
int a4(int c) { if (1) f(); else f(); return 0; }
int a5(int c) { 1 ? f() : f(); return 0; }
int a6(int c) { c ? 2 : f(); return 0; }
int a7(int c) { c ? g() : 2; return 0; }
int a8(int c) { c ? f() : g(); return 0; }
int a9(int c) { c || k(1); return 0; }
int b1(int c) { return 0; f(); }
int b2(int c) { if (0) k(1); return 0; }
int b3(int c) { ({ k(1); }); ({ c; }); return 0; }
int b4(int c) { c && g(); c || (g(), 1); f() + 1; f() + g(); !f(); -f(); (f()); return 0; }
int b5(int c) { c ? g() : c; c ? c : g(); 0 ? f() : 2; return 0; }
int b6(int c) { while (0) f(); return 0; }
int main(void) { return 0; }
