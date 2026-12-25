void f() {} struct M { int v; M(int x) : v(x) {} }; struct N {}; 
void tm(M a);
void tm(M) {}
void tw(int, M b) {}
void tr(int &r) {}
int main() { N q;
    ::tw(1, q);
    ::tr(3);
    tm(q);
    (tm)(q);
    return 0; }
