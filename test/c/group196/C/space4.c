int __attribute__((address_space(1))) *x1; int *x2; void __attribute__((address_space(1))) *x3; void *x4; float __attribute__((address_space(2))) *x5; char __attribute__((address_space(1))) *x6;
void g(int c) { x2 = c ? x1 : x2;
 x4 = c ? x3 : x4;
 (void)(c ? x1 : x3);
 (void)(c ? x1 : 0);
 long l = x1 - x2;
 l = x4 - x3;
 c = x1 == x2;
 c = x5 < x1; c = x3 == x4; c = x1 == 0; }
