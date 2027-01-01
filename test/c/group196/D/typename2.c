// records with no tag, functions, arrays and places that are none, by their written types (1.6.196)
typedef struct { int a; } An;
typedef int fn_t(int);
typedef int arr_t[3];
int g(int);
void u1(An x) { x = 1; int i = x; x + x; x.b = 1; }
void u2(fn_t *f) { f(); f(1, 2); f("s"); int i = f; f = 3; }
void u3(arr_t a) { arr_t b; b = a; b++; int *p = b; double *d = b; int q = b; }
void u4(void) { g(g); g = 0; g(1)(2); 5(1); "s"(); int i = g; void *v = g; }
void u5(const int *p) { *p = 1; int *q = p; p[0]++; const int c = 1; c = 2; c += 1; }
void u6(void) { 1 = 2; int a; a + 1 = 3; &a = 0; (a) = 1; (char)a = 1; a++ = 1; }
void u7(void) { goto nowhere; break; continue; case 1: ; default: ; }
int u8(void) { return; }
void u9(void) { return 1; }
int main(void) { return 0; }
