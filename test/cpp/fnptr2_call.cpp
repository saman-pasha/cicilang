void take(int (*f)(int)) {}
void g(double) {}
int main() { take(g); return 0; }
