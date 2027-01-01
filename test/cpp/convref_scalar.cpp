struct C { int c; };
struct D { int d; operator int() const { return d; } };
int main() { D d{5}; const C &r = d; return r.c; }
