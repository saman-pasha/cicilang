union U { int a; } @;
enum E { A @ };
enum F { B, C = 1 @, D };
enum G { G0 } @;
int g(void) { return A + B + C + D + u1; }
