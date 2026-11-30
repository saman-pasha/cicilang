struct A { void take(void *p) {} };
void g() {}
int main() { A a; a.take(g); return 0; }
