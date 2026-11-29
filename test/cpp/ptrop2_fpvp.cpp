int h();
void g(void *vp) { int (*fp)() = h; fp -= 2; vp += 1; }
int main() { return 0; }
