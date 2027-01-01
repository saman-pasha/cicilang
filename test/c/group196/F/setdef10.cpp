int g(int x) { return x + 1; } int g(long x) { return x * 2; } double g(double x) { return x / 2; }
int (*a[2][2])(int) = {g, g, g, g}; int main() { static int (*b[2][2])(int) = {{g, g}, {g}}; return a[1][1](1) + b[1][0](1) - 4; }
