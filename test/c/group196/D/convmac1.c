// the note of the macro that writes a converted value, at a value's place alone (1.6.196)
#define M 300
void f1(void) { char c = M; }
void f2(void) { char c = M + 0; }
void f3(void) { char c = 0 + M; }
void f4(void) { char c = (M); }
#define F(x) x
void f5(void) { char c = F(300); }
void f6(void) { char c = F(M); }
#define G(x) 301
void f7(void) { char c = G(1); }
void f8(void) { char c = G(1) + 0; }
#undef M
#define M 2
void f9(void) { char c = M; }
void f10(int i) { char c = i ? G(1) : 0; }
void f11(int i) { char c = -G(1); }
void f12(int i) { char c = ~G(1); }
void g(char);
char f16(int i) { return G(1); }
