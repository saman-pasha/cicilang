struct C3 { double v; };
void f(const void *);
void g(void *);
void h(C3 *);
int main() { C3 c; const C3 cc{1}; int i = 1; const int ci = 2;
 f(c); f(cc); f(i);
 g(c);
 g(cc);
 g(i);
 g(ci);
 f(3);
 f(C3());
 h(c); }
