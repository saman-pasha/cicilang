// a block's prototype over a class that is not whole
struct I;
int f1() { int a(struct I i); int b(I i, int k); I c(int); int (*p)(I j) = 0; return p == 0; }
