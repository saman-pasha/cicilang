struct M { int v; M(int x) : v(x) {} }; struct N {}; void tm(M) {} void tn(int *) {} namespace n { void tm(M) {} }
int main() { N q;
    ::tm(q);
    n::tm(q);
    ::tn(3);
    return 0; }
