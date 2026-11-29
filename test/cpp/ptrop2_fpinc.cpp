int h();
void g() { int (*fp)() = h; ++fp; }
int main() { return 0; }
