int (*fp)(void) = &nope;
int g = nope2;
int h(void) { static int k = nope3; return k; }
int main(void) { return 0; }
