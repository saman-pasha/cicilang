// ... and where the parse stops at the name (1.6.214).
typedef int P;
int f(int P) { P x = 3; return x; }
struct Q { int k; };
int g(int Q) { return (Q) 3; }
