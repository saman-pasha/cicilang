struct H { const unsigned &u; const int &i; H(int &x) : u(x), i(x) {} };
struct K { const char *const &s; K(const char (&b)[3]) : s(b) {} };
struct L { const bool &b; L(int *p) : b(p) {} };
struct N { const long &l; int &&r; N(int &x, long &y) : l(y), r(y) {} };
struct O { const int *const &p; const char &c; O(int *&q, char &d) : p(q), c(d) {} };
int main() { return 0; }
