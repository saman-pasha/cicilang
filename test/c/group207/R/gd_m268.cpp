struct K { K(int, ...) : k(1) {} K(const char *) : k(2) {} int k; }; int main() { K a("x"); K b(a); K c(K(3)); K d = K(4, 5); return a.k * 1000 + b.k * 100 + c.k * 10 + d.k - 2211; }
