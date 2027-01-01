int f(char *, int) { return 1; } int f(char *, long) { return 1; } int main() { return f("a", 1u); }
