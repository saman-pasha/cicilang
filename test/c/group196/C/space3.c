typedef int __attribute__((address_space(1))) i1; int i0;
int __attribute__((address_space(1))) *x1; int *x2; const int __attribute__((address_space(1))) *x4; __attribute__((address_space(1))) volatile int *x5; int * __attribute__((address_space(1))) *y1; int * const __attribute__((address_space(1))) *y2; int **y3; int __attribute__((address_space(1))) **y4;
void h(int __attribute__((address_space(1))) *y); void hh(int *); i1 comp = 3; 
int *k2(int c) {
 x2 = x1; x2 = x4;
 x2 = x5;
 y3 = y1;
 y3 = y2; y3 = y4;
 x2 = c ? x1 : x2;
 h(x2);
 int *z = x1;
 int a = x1 == x2;
 int b = x1 < x2;
 long l = x1 - x2;
 int *bad = &comp;
 x2 = (int *)x1;
 char *ch = x1;
 void *v = x1; x1 = v;
 i1 *w = x2;
 return x1; }
