static int none(int x) { (void)x; }
static int some(int x) { if (x) return 1; }
int main(void) { return 0 ? none(0) + some(1) : 0; }
