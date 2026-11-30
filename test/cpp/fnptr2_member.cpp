struct A { void take(int (*f)(int)) {} };
void g(double) {}
int main() { A a; a.take(g); return 0; }
