int h();
void g() { int (*fp)() = h; fp -= 1; }
int main() { return 0; }
