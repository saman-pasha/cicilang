int a[2], b[3];
int main() { auto &x = a, &y = b; return x[0] + y[0]; }
