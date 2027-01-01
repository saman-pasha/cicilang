struct P { int x, y; };
static const int d[2][2] = {4, 5, 6, 7};
static const int e[2][2] = {1, 2};
static const P p[2] = {1, 2, 3, 4};
enum { E = d[1][0], F = p[1].x, G = e[1][1] };
struct B { int k : d[1][0]; };
int main() { B b = {31}; return E + F + G + b.k - 40; }
