int t1(void);
int l1(void) __attribute__((weak, alias("t1")));
int main(void) { return l1() - 1; }
