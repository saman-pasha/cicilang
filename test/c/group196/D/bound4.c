struct E { int a[sizeof(struct Nope)]; };
int main(void) { return 0; }
