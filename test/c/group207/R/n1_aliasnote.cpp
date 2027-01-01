int t1(void) { return 1; }
int l1(void) __attribute__((weak, alias("t1")));
int main(void) { return l1() - 1; }
