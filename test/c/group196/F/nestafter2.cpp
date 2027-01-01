struct Out { struct Jay { int j; }; struct Inn { Jay k; int v() const { return k.j; } }; int q; };
int main() { Out::Inn i; i.k.j = 1; return i.v() - 1; }
