struct G { operator int() const { return 1; } operator long() const { return 2; } }; int f(double) { return 0; } int main() { G x; f(x); }
