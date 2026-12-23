// one brace too many around a scalar (1.6.196)
int f() { return {{1}}; }
int g() { return {1}; }
double g2() { return {{{2}}}; }
int main() { int x{{4}}; int y{5}; return x + y + f() + g(); }
