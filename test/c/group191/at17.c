int f2(void); void f(void) __attribute__((alias("f2")));
int main(void){return 0;}
