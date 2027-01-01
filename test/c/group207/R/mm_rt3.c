static int none(int x) { (void)x; }
int nn(int x) { x++; }
int main(void) { return none(0) + nn(3); }
