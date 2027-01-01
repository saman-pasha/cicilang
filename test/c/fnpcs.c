__attribute__((pcs("bad"))) void q1(void);
__attribute__((pcs("x"))) void (*q2)(void);
int main(void) { return 0; }
